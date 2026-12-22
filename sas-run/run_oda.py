"""Run the site's SAS code blocks on SAS OnDemand for Academics (via saspy)
and save their output for the website.

  python3 sas-run/extract_sas.py          # 1. extract SAS blocks -> manifest.json
  python3 sas-run/run_oda.py              # 2. run on ODA -> sas-output/
  quarto render                           # 3. pages show SAS output

Options
  --page adam/adsl [--page ...]   only these pages
  --force                         re-run pages even if output is up to date
  --upload                        re-upload the example data

Output per block (key = sha1 of the SAS code, see extract_sas.py):
  sas-output/<page>/<key>.lst     listing output (ODS LISTING)
  sas-output/<page>/<key>.html    ODS HTML5 output (rendered as tables on the site)
  sas-output/<page>/<key>.log     SAS log of the block
  sas-output/<page>/<key>.json    status (ok / warning / error), messages
  sas-output/<page>/<key>*.png    ODS graphics

Blocks of one page run in order in one clean WORK library, so later blocks
can use data sets created by earlier ones.  SDTM / ADAM point at the
exported pharmaverse example data (sas-run/export_data.R).
"""
import argparse
import datetime as dt
import json
import pathlib
import re
import sys
import tempfile
import time

import saspy

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / "sas-run" / "data"
OUT = ROOT / "sas-output"

# pages whose R code uses tern's synthetic ADTTE/ADSL: put that library first
TERN_PAGES = {"tlg/figures"}

# statement that closes any open quote / comment / step after a failing block
RECOVER = ";*';*\";*/;quit;run;"

# user names in home-directory paths (C:\Users\<id>, /home/<id>, ODA's
# /home/u<id>) must not end up in the published output
_HOME_RE = re.compile(r"([A-Za-z]:[\\/]Users[\\/]|/home/|/Users/)[^\\/\s\"'<>“”]+")


def scrub(text: str) -> str:
    return _HOME_RE.sub(r"\1USER", text)


def log_messages(log: str):
    errs, warns = [], []
    for line in log.splitlines():
        if re.match(r"^ERROR( \d+-\d+)?:", line):
            errs.append(line.strip())
        elif re.match(r"^WARNING( \d+-\d+)?:", line):
            warns.append(line.strip())
    return errs, warns


CSS_RULE = re.compile(r"([^{}]+)\{([^{}]*)\}")


def scope_css(css: str, cls: str = ".sas-html-output") -> str:
    """Prefix every selector of an ODS stylesheet with cls.  The ODS CSS has
    global element rules (a:link, table, .r {text-align:right}, ...) that
    would otherwise leak into the whole Quarto page (blue navbar links,
    right-aligned R code blocks)."""
    css = re.sub(r"/\*.*?\*/", "", css, flags=re.S)
    return CSS_RULE.sub(
        lambda m: ", ".join(cls + " " + s.strip()
                            for s in m.group(1).split(",") if s.strip())
        + " {" + m.group(2) + "}", css)


class Runner:
    def __init__(self, cfgname: str):
        self.sas = saspy.SASsession(cfgname=cfgname, results="TEXT")
        self.cfg = cfgname
        self.sas.submit("%let _h=%sysget(HOME);")
        self.home = self.sas.symget("_h").strip()
        self.base = f"{self.home}/sas2r"
        print(f"connected, SAS {self.sas.sasver}, home = {self.home}")

    def submit(self, code: str):
        r = self.sas.submit(code, results="TEXT")
        return r.get("LOG", ""), r.get("LST", "")

    def clean_html(self, html: str) -> str:
        """Turn an ODS HTML5 page into an embeddable fragment: keep <style>
        blocks (scoped to .sas-html-output, see scope_css) and the contents
        of <body>.  <img> tags are dropped: the fragments keep only tables,
        and graphics are appended separately from the fetched text-run PNGs
        (ODS numbers image files per session run, so the fragment's src
        points at a name that does not exist locally)."""
        styles = "\n".join("<style>" + scope_css(c) + "</style>"
                           for c in re.findall(r"<style[^>]*>(.*?)</style>",
                                               html, re.S | re.I))
        m = re.search(r"<body[^>]*>(.*)</body>", html, re.S | re.I)
        body = re.sub(r"<img[^>]*>", "", m.group(1) if m else html)
        # ODS pads listing <pre> lines to the line size with trailing blanks
        body = re.sub(
            r"(<pre[^>]*>)(.*?)(</pre>)",
            lambda p: p.group(1) + "\n".join(
                l.rstrip() for l in p.group(2).split("\n")) + p.group(3),
            body, flags=re.S | re.I)
        return (styles + "\n" + body).strip()

    def submit_html(self, code: str, remote_dir: str, key: str):
        """Run code with ODS HTML5 into a UTF-8 file on the SAS side and pull
        it back in binary.  Reading our own file keeps non-ASCII output
        intact: saspy's text results arrive in the session encoding (e.g.
        EUC-CN) but are decoded as UTF-8, which garbles localized output.
        Returns (html_fragment, log)."""
        remote = f"{remote_dir}/{key}_run.html"
        log, _ = self.submit(
            f'filename _sp_html "{remote}" encoding=\'utf-8\';\n'
            # bitmap_mode=inline embeds graphs as base64 in the HTML; without
            # it ODS HTML5 writes {key}h*.png sidecars into the SAS session
            # CWD (our repo root) instead of next to the HTML file.
            "ods html5 file=_sp_html style=htmlblue options(bitmap_mode='inline');\n"
            f"{code}\n"
            "ods html5 close;\n"
            "filename _sp_html clear;")
        with tempfile.NamedTemporaryFile(suffix=".html", delete=False) as t:
            tmp = pathlib.Path(t.name)
        try:
            self.sas.download(str(tmp), remote)
            raw = tmp.read_text(encoding="utf-8", errors="replace")
        finally:
            tmp.unlink(missing_ok=True)
        self.submit(f'%let _rc=%sysfunc(filename(_f,{remote}));'
                    f'%let _rc=%sysfunc(fdelete(&_f));')
        return self.clean_html(raw), log

    def mkdir(self, path: str):
        self.submit(f'options dlcreatedir; libname _mk "{path}"; libname _mk clear;')

    def mkdirs(self, path: str):
        """DLDCREATEDIR creates one level per LIBNAME, so walk the path."""
        rel = path[len(self.base):].strip("/").split("/")
        cur = self.base
        for part in rel:
            cur += "/" + part
            self.mkdir(cur)

    # ---------------------------------------------------------------- data
    def data_ready(self) -> bool:
        self.submit(f'%let _ok=%sysfunc(fileexist({self.base}/data/sdtm/dm.sas7bdat));')
        return str(self.sas.symget("_ok")).strip() == "1"

    def upload_data(self):
        for lib_dir in sorted(p for p in DATA.iterdir() if p.is_dir()):
            lib = lib_dir.name
            xdir, ddir = f"{self.base}/xpt/{lib}", f"{self.base}/data/{lib}"
            self.mkdir(xdir)
            self.mkdir(ddir)
            for xpt in sorted(lib_dir.glob("*.xpt")):
                print(f"  upload {lib}/{xpt.name} ({xpt.stat().st_size / 1e6:.1f} MB)")
                res = self.sas.upload(str(xpt), f"{xdir}/{xpt.name}", overwrite=True)
                if not res.get("Success"):
                    sys.exit(f"upload failed: {res}")
                log, _ = self.submit(f"""
                    libname _x xport "{xdir}/{xpt.name}";
                    libname _d "{ddir}";
                    proc copy in=_x out=_d memtype=data; run;
                    libname _x clear; libname _d clear;""")
                errs, _ = log_messages(log)
                if errs:
                    sys.exit(f"conversion of {xpt.name} failed:\n" + "\n".join(errs))

    # ---------------------------------------------------------------- pages
    def page_preamble(self, page: str) -> str:
        outdir = f"{self.base}/out/{page}"
        adam = f'"{self.base}/data/adam"'
        if page in TERN_PAGES:
            adam = f'("{self.base}/data/adamtern" "{self.base}/data/adam")'
        return f"""
            proc datasets lib=work kill nolist; quit;
            ods _all_ close;
            options dlcreatedir nocenter nodate nonumber ls=132 ps=32767
                    formchar="|----|+|---+=|-/\\<>*" validvarname=v7;
            %let root   = {self.base}/proj;
            %let pgm    = {self.base}/proj/programs;
            %let outdir = {outdir};
            libname _mk "{self.base}/proj"; libname _mk "{outdir}"; libname _mk clear;
            libname sdtm "{self.base}/data/sdtm" access=readonly;
            libname adam {adam} access=readonly;
            ods listing gpath="{outdir}";
            ods graphics on / reset=all imagefmt=png width=7in height=4.5in;
        """

    def run_page(self, page: str, blocks: list):
        outdir_local = OUT / page
        outdir_local.mkdir(parents=True, exist_ok=True)
        remote_out = f"{self.base}/out/{page}"
        self.mkdirs(remote_out)
        log, _ = self.submit(self.page_preamble(page))
        errs, _ = log_messages(log)
        if errs:
            print("   preamble errors:\n   " + "\n   ".join(errs))

        for b in blocks:
            key = b["key"]
            if b["skip"]:
                print(f"   {b['block']:02d} skip ({b['skip']})")
                for f in outdir_local.glob(f"{key}*"):
                    f.unlink()
                continue
            code = (ROOT / b["file"]).read_text(encoding="utf-8")
            t0 = time.time()
            self.submit("%let _prev=&syslast;")
            log, lst = self.submit(
                f'ods graphics / reset=index imagename="{key}";\n{code}\n{RECOVER}')
            secs = round(time.time() - t0, 1)
            errs, warns = log_messages(log)
            status = "error" if errs else "warning" if warns else "ok"

            autoprint, autoprint_n = None, None
            if status != "error" and not lst.strip() and not self.has_png(remote_out, key):
                # graphics-only blocks (SGPLOT) print no listing on purpose:
                # the PNG fetched below is their output, just like on the R side
                prev = (self.sas.symget("_prev") or "").strip()
                autoprint, lst, autoprint_n = self.autoprint(prev)

            html = ""
            if status != "error":
                hcode = code if autoprint is None else \
                    f"proc print data={autoprint}(obs=6) width=min; run;"
                # images from the html rerun go under "{key}h": the fragment's
                # <img> tags are stripped (see clean_html) and these copies are
                # thrown away, so the text-run PNGs stay the single source
                hcode = f'ods graphics / reset=index imagename="{key}h";\n' + hcode
                html, _ = self.submit_html(hcode, remote_out, key)
                if "<table" not in html.lower():
                    html = ""    # e.g. graphics-only; images are fetched below

            for f in outdir_local.glob(f"{key}*"):
                f.unlink()
            lst, html, log = scrub(lst), scrub(html), scrub(log)
            lst = lst.replace("\f", "").strip("\n")
            # drop the trailing whitespace SAS pads listing lines with
            lst = "\n".join(l.rstrip() for l in lst.splitlines())
            if lst.strip():
                (outdir_local / f"{key}.lst").write_text(lst + "\n", encoding="utf-8")
            if html.strip():
                (outdir_local / f"{key}.html").write_text(html + "\n", encoding="utf-8")
            (outdir_local / f"{key}.log").write_text(log, encoding="utf-8")

            images = self.fetch_images(remote_out, key, outdir_local)
            meta = {"page": page, "block": b["block"], "status": status,
                    "errors": errs, "warnings": warns, "images": images,
                    "autoprint": autoprint, "autoprint_n": autoprint_n,
                    "html": bool(html.strip()),
                    "seconds": secs, "sas_version": self.sas.sasver,
                    "sas_cfg": self.cfg,
                    "run_at": dt.datetime.now().isoformat(timespec="seconds")}
            (outdir_local / f"{key}.json").write_text(
                json.dumps(meta, ensure_ascii=False, indent=1), encoding="utf-8")
            flag = {"ok": "ok  ", "warning": "WARN", "error": "ERR "}[status]
            print(f"   {b['block']:02d} {flag} {secs:5.1f}s  lst={len(lst.splitlines()):4d} "
                  f"img={len(images)}" + (f"  {errs[0][:90]}" if errs else ""))

        # remove output of blocks that no longer exist on the page
        keys = {b["key"] for b in blocks}
        for f in outdir_local.iterdir():
            if f.name[:10] not in keys:
                f.unlink()

    def has_png(self, remote_dir: str, key: str) -> bool:
        """Did the last text run write a PNG for this block?"""
        for name in self.sas.dirlist(remote_dir) or []:
            if (name.startswith(key) and not name.startswith(f"{key}h")
                    and name.lower().endswith(".png")):
                return True
        return False

    def autoprint(self, prev: str):
        """Block printed nothing: show the first rows of the data set it
        created last (like R's head()).  Only when this block actually
        created a data set, i.e. &syslast changed from before the block.
        Returns (dataset, listing, rows shown = min(nobs, 6)); the site
        quotes the actual row count so small data sets do not get a
        "first 6 rows" caption that is wrong."""
        self.submit("%let _last=&syslast;")
        last = (self.sas.symget("_last") or "").strip()
        if not last or last.upper() == "_NULL_" or last.upper() == prev.upper():
            return None, "", None
        n = 6
        member = last.split(".")[-1]
        self.submit(f"proc sql noprint; select nobs into :_an from "
                    f"dictionary.tables where libname='WORK' "
                    f"and memname='{member.upper()}'; quit;")
        nobs = str(self.sas.symget("_an") or "").strip()
        if nobs.isdigit():
            n = min(int(nobs), 6)
        # a very wide data set (e.g. ADAE, 100+ columns) cannot be shown as a
        # readable head() table: show no table rather than an unreadable one
        self.submit(f"proc sql noprint; select count(*) into :_av from "
                    f"dictionary.columns where libname='WORK' "
                    f"and memname='{member.upper()}'; quit;")
        nvar = str(self.sas.symget("_av") or "").strip()
        if nvar.isdigit() and int(nvar) > 30:
            return None, "", None
        _, lst = self.submit(f"proc print data={last}(obs=6) width=min; run;")
        return last, lst, n

    def fetch_images(self, remote_dir: str, key: str, local_dir: pathlib.Path):
        files = self.sas.dirlist(remote_dir) or []
        got = []
        for name in sorted(files):
            if not (name.startswith(key) and name.lower().endswith(".png")):
                continue
            if name.startswith(f"{key}h"):    # html-rerun copy, see run_page
                self.submit(f'%let _rc=%sysfunc(filename(_f,{remote_dir}/{name}));'
                            f'%let _rc=%sysfunc(fdelete(&_f));')
                continue
            self.sas.download(str(local_dir / name), f"{remote_dir}/{name}")
            self.submit(f'%let _rc=%sysfunc(filename(_f,{remote_dir}/{name}));'
                        f'%let _rc=%sysfunc(fdelete(&_f));')
            got.append(name)
        return got


def up_to_date(page: str, blocks: list) -> bool:
    for b in blocks:
        if not b["skip"] and not (OUT / page / f"{b['key']}.json").exists():
            return False
    return True


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--page", action="append", help="page, e.g. adam/adsl")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--upload", action="store_true")
    ap.add_argument("--cfg", default="oda_ap1",
                    help="saspy config in ~/.config/saspy/sascfg_personal.py "
                         "(oda_us1, oda_us2, oda_eu, oda_ap1, oda_ap2)")
    a = ap.parse_args()

    manifest = json.loads((ROOT / "sas-run" / "manifest.json").read_text(encoding="utf-8"))
    pages = {}
    for b in manifest:
        pages.setdefault(b["page"], []).append(b)
    if a.page:
        unknown = set(a.page) - set(pages)
        if unknown:
            sys.exit(f"unknown page(s): {', '.join(sorted(unknown))}")
        pages = {p: pages[p] for p in a.page}

    todo = {p: bl for p, bl in pages.items() if a.force or not up_to_date(p, bl)}
    if not todo:
        print("all pages up to date (use --force to re-run)")
        return

    r = Runner(a.cfg)
    try:
        for p in (r.base, f"{r.base}/xpt", f"{r.base}/data",
                  f"{r.base}/out", f"{r.base}/proj"):
            r.mkdir(p)    # dlcreatedir makes one level at a time
        if a.upload or not r.data_ready():
            print("uploading example data ...")
            r.upload_data()
        for page, blocks in todo.items():
            print(f"== {page} ({len(blocks)} blocks)")
            r.run_page(page, blocks)
    finally:
        r.sas.endsas()

    summary = {"ok": 0, "warning": 0, "error": 0}
    for f in OUT.glob("**/*.json"):
        summary[json.loads(f.read_text(encoding="utf-8"))["status"]] += 1
    print("summary:", summary)


if __name__ == "__main__":
    main()
