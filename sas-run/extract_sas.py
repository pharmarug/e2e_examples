"""Extract the SAS code of every ::: {.sas-r} block in the site's .qmd pages.

Writes
  sas-run/programs/<page>/<NN>_<key>.sas   one program per block
  sas-run/manifest.json                    page, block no., key, skip reason

<key> = first 10 hex chars of sha1(SAS code).  The Lua filter
(filters/sas-r.lua) computes the same key from the code block it renders and
looks for sas-output/<page>/<key>.lst / .log / .json / <key>_*.png — so output
is only ever shown next to the exact code that produced it.

A block is skipped (not run) when
  * its div has sas-eval="false", or
  * its div has sas-output="none" (output deliberately hidden on the site:
    the original R side prints nothing, so both sides show code only), or
  * it only makes sense in a real project (includes programs, imports files,
    hard-coded /project/... paths, sends output to RTF/PDF files, X commands).
"""
import hashlib
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
PROG = ROOT / "sas-run" / "programs"

DIV_OPEN = re.compile(r"^(:{3,})\s*\{([^}]*)\}\s*$")
DIV_CLOSE = re.compile(r"^:{3,}\s*$")

SKIP_PATTERNS = [
    (r"%include\b", "%include 外部程序"),
    (r"proc\s+import\b", "PROC IMPORT 外部文件"),
    (r"[\"']/project/", "示意性的项目路径"),
    (r"\binfile\s+[\"']", "读取外部文件"),
    (r"^\s*x\s+[\"']", "X 命令"),
    (r"\bsystask\b", "SYSTASK 命令"),
]


# libname statements for the standard libraries are replaced: the runner
# defines SDTM / ADAM / RAW itself (pointing at the exported example data)
STD_LIBNAME = re.compile(r"^\s*libname\s+(sdtm|adam|raw)\s+[^;]*;", re.I | re.M)


def runnable(code: str) -> str:
    return STD_LIBNAME.sub(
        lambda m: f"/* [sas-run] {m.group(1).upper()} 库已由运行器定义 */", code)


def key_of(code: str) -> str:
    return hashlib.sha1(code.encode("utf-8")).hexdigest()[:10]


def sas_blocks(text: str):
    """Yield (block_no, line_no, attrs, code) for each .sas-r div."""
    lines = text.replace("\r\n", "\n").split("\n")
    n, i = 0, 0
    while i < len(lines):
        m = DIV_OPEN.match(lines[i])
        if not (m and re.search(r"(^|\s)\.sas-r(\s|$)", m.group(2))):
            i += 1
            continue
        n += 1
        attrs, start, code = m.group(2), i + 1, None
        i += 1
        depth = 1
        while i < len(lines) and depth:
            ln = lines[i]
            if code is None and ln.strip().startswith("```sas"):
                buf = []
                i += 1
                while not lines[i].strip().startswith("```"):
                    buf.append(lines[i].expandtabs(4))
                    i += 1
                code = "\n".join(buf)
            elif DIV_OPEN.match(ln):
                depth += 1
            elif DIV_CLOSE.match(ln):
                depth -= 1
            i += 1
        yield n, start, attrs, code or ""


def main():
    manifest = []
    for qmd in sorted(ROOT.glob("**/*.qmd")):
        rel = qmd.relative_to(ROOT).with_suffix("").as_posix()
        if rel.startswith(("_", "sas-")):
            continue
        for n, line, attrs, code in sas_blocks(qmd.read_text(encoding="utf-8")):
            key = key_of(code)
            prog = runnable(code)
            skip = None
            if re.search(r'sas-eval\s*=\s*"?false"?', attrs):
                skip = 'sas-eval="false"'
            elif re.search(r'sas-output\s*=\s*"?none"?', attrs):
                skip = 'sas-output="none"'
            elif re.search(r'sas-run\s*=\s*"?true"?', attrs):
                pass    # explicit opt-in: run even if a skip pattern matches
            else:
                for pat, why in SKIP_PATTERNS:
                    if re.search(pat, prog, re.I | re.M):
                        skip = why
                        break
            d = PROG / rel
            d.mkdir(parents=True, exist_ok=True)
            f = d / f"{n:02d}_{key}.sas"
            f.write_text(prog + "\n", encoding="utf-8")
            manifest.append({"page": rel, "block": n, "line": line, "key": key,
                             "file": f.relative_to(ROOT).as_posix(), "skip": skip})
    (ROOT / "sas-run" / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
    run = sum(1 for m in manifest if not m["skip"])
    print(f"{len(manifest)} SAS blocks, {run} to run, {len(manifest) - run} skipped")


if __name__ == "__main__":
    main()
