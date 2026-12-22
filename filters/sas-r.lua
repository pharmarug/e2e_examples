--[[
sas-r.lua — turn a `::: {.sas-r}` div into a SAS / R comparison tabset.

Usage in a .qmd file:

  ::: {.sas-r}
  ```sas
  data adsl; set dm; run;
  ```

  ```{r}
  adsl <- dm
  ```
  :::

Everything before the first R block (a knitr `.cell` div or a ```r code
block) is treated as the SAS side; everything from there on is the R side
(code + any rendered output).

Output: a panel-tabset with three tabs that stay in sync across the page
(group = "sas-r"):
  * 并排对比 / Side by side — SAS code | R code in two columns,
                               R output full width underneath
  * SAS                     — SAS code only
  * R                       — R code + output

Optional attributes on the div:
  sas-title / r-title   override the column captions
  sas-output="none"     show no SAS output at all (used for blocks where the
                        original R side prints nothing, so both sides stay
                        comparable: code only)

SAS output: if sas-run/run_oda.py has produced
  sas-output/<page>/<key>.{json,lst,log,png}   (key = sha1(SAS code)[1:10])
it is shown in the SAS tab and next to the R output in the side-by-side tab.
Output is looked up by the hash of the SAS code, so editing the code hides
stale output until the block is re-run.
--]]

local function has_class(el, cls)
  return el.classes and el.classes:includes(cls)
end

-- is this block the start of the R side?
local function is_r_block(b)
  if b.t == "Div" and has_class(b, "cell") then return true end
  if b.t == "CodeBlock" and (has_class(b, "r") or has_class(b, "R")) then
    return true
  end
  return false
end

local function clone_all(blocks)
  local out = pandoc.List()
  for _, b in ipairs(blocks) do out:insert(b:clone()) end
  return out
end

-- split R blocks into code-only and output-only lists (for side-by-side)
local function split_r(blocks)
  local code, output = pandoc.List(), pandoc.List()
  for _, b in ipairs(blocks) do
    if b.t == "Div" and has_class(b, "cell") then
      local c, o = pandoc.List(), pandoc.List()
      for _, child in ipairs(b.content) do
        if child.t == "CodeBlock" then
          c:insert(child:clone())
        else
          o:insert(child:clone())
        end
      end
      if #c > 0 then
        local cd = b:clone(); cd.content = c; code:insert(cd)
      end
      if #o > 0 then
        local od = b:clone(); od.content = o; output:insert(od)
      end
    elseif b.t == "CodeBlock" then
      code:insert(b:clone())
    else
      output:insert(b:clone())
    end
  end
  return code, output
end

local function caption(text, cls)
  return pandoc.Div(
    { pandoc.Plain({ pandoc.Strong({ pandoc.Str(text) }) }) },
    pandoc.Attr("", { "sas-r-caption", cls })
  )
end

local function is_timing_note(t)
  -- SAS prints "... 所用时间（总处理时间）:" plus two indented timing lines
  -- after every procedure; they are noise next to the real messages.
  return t:match("所用时间") or t:match("used %(Total process time%)")
    or t:match("^%s*实际时间") or t:match("^%s*CPU 时间")
    or t:match("^%s*real time") or t:match("^%s*cpu time")
end

local function is_page_header(t)
  return t == "SAS 系统" or t == "The SAS System"
end

-- listing output: only the page header lines are dropped; data rows (which
-- often start with a digit, e.g. "  1 ...") must be kept untouched
local function clean_lst(s)
  local lines = {}
  for line in (s .. "\n"):gmatch("([^\n]*)\n") do
    local t = line:gsub("%c", ""):gsub("%s+$", "")
    if not is_page_header(t) then lines[#lines + 1] = t end
  end
  local text = table.concat(lines, "\n"):gsub("^%s*\n+", "")
  return text:gsub("\n+$", "")
end

-- SAS log fallback: drop the echoed source lines (prefixed with line
-- numbers), page headers and the "... 所用时间" timing notes
local function clean_log(s)
  local lines = {}
  for line in (s .. "\n"):gmatch("([^\n]*)\n") do
    local t = line:gsub("%c", ""):gsub("%s+$", "")
    if not line:match("^%s*%d+%s") and not is_page_header(t)
        and not is_timing_note(t) then
      lines[#lines + 1] = t
    end
  end
  local text = table.concat(lines, "\n"):gsub("\n\n\n+", "\n\n"):gsub("^%s*\n+", "")
  return text:gsub("\n+$", "")
end

-- ------------------------------------------------------------------ SAS output
local function read_file(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("a"); f:close()
  -- output files are written on Windows with CRLF; pandoc turns "\r\n" in raw
  -- HTML into blank lines, so normalise to LF here
  return (s:gsub("\r\n", "\n"))
end

local function json_decode(s)
  if pandoc.json then return pandoc.json.decode(s, false) end
  return quarto.json.decode(s)
end

-- skip reason for a block key, from sas-run/manifest.json (blocks the
-- runner deliberately does not execute, e.g. %include of project programs)
local skip_map
local function skip_reason(key)
  if skip_map == nil then
    skip_map = {}
    local man = read_file((quarto.project.directory or ".") .. "/sas-run/manifest.json")
    if man then
      local ok, data = pcall(json_decode, man)
      if ok and type(data) == "table" then
        for _, r in ipairs(data) do
          if r.key and r.skip ~= nil and r.skip ~= pandoc.json.null then
            skip_map[r.key] = tostring(r.skip)
          end
        end
      end
    end
  end
  return skip_map[key]
end

-- page path relative to the project, without extension, e.g. "adam/adsl"
local page_rel, page_depth
local function page_info()
  if page_rel then return page_rel, page_depth end
  local input = quarto.doc.input_file:gsub("\\", "/")
  local proj = (quarto.project.directory or ""):gsub("\\", "/")
  local rel = input
  if proj ~= "" and input:sub(1, #proj) == proj then rel = input:sub(#proj + 2) end
  page_rel = rel:gsub("%.qmd$", "")
  local _, slashes = page_rel:gsub("/", "")
  page_depth = slashes
  return page_rel, page_depth
end

local function sas_output(sas_blocks)
  local code
  for _, b in ipairs(sas_blocks) do
    if b.t == "CodeBlock" and has_class(b, "sas") then code = b.text; break end
  end
  if not code then return nil end
  local key = pandoc.utils.sha1(code):sub(1, 10)
  local page, depth = page_info()
  local dir = (quarto.project.directory or ".") .. "/sas-output/" .. page .. "/"
  local meta_s = read_file(dir .. key .. ".json")
  if not meta_s then
    local why = skip_reason(key)
    if why then
      return pandoc.List({ pandoc.Div({ pandoc.Plain({ pandoc.Str(
        "该块未在站点运行（" .. why .. "），SAS 代码仅供参考") }) },
        pandoc.Attr("", { "sas-run-meta", "sas-skip-note" })) })
    end
    return nil
  end
  local meta = json_decode(meta_s)

  local out = pandoc.List()
  if meta.status == "error" then
    local items = pandoc.List()
    for _, e in ipairs(meta.errors or {}) do items:insert({ pandoc.Plain({ pandoc.Code(e) }) }) end
    out:insert(pandoc.Div({
      pandoc.Para({ pandoc.Strong({ pandoc.Str("SAS 运行出错") }) }),
      pandoc.BulletList(items) }, pandoc.Attr("", { "sas-run-error" })))
  end
  local html = read_file(dir .. key .. ".html")
  local lst  = read_file(dir .. key .. ".lst")
  local has_html = html ~= nil and html:match("%S") ~= nil
  local has_img = meta.images ~= nil and #meta.images > 0
  if (has_html or lst) and meta.autoprint and meta.autoprint ~= pandoc.json.null then
    -- rows actually shown = min(nobs, 6), see run_oda.py autoprint()
    local n = 6
    if type(meta.autoprint_n) == "number" then
      n = math.floor(meta.autoprint_n + 0.5)
    end
    out:insert(pandoc.Div({ pandoc.Plain({ pandoc.Str("代码本身无打印输出，以下自动显示 "),
      pandoc.Code(tostring(meta.autoprint)), pandoc.Str(" 的前 " .. n .. " 行（类似 R 的 head()）") }) },
      pandoc.Attr("", { "sas-run-meta", "sas-autoprint" })))
  end
  if has_html then
    out:insert(pandoc.RawBlock("html",
      '<div class="sas-html-output">' .. html .. "</div>"))
  elseif has_img then
    -- graphics-only block: the images below are the output; the listing /
    -- log only carries procedure notes
  elseif lst then
    local text = clean_lst(lst)
    if text:match("%S") then
      out:insert(pandoc.CodeBlock(text, pandoc.Attr("", { "sas-lst" })))
    end
  elseif meta.status ~= "error" then
    -- no table / listing output (options, libname, ...): show the SAS log,
    -- without the echoed source lines the log prefixes with line numbers
    local log = read_file(dir .. key .. ".log")
    if log then
      local text = clean_log(log)
      if text:match("%S") then
        out:insert(pandoc.Div({ pandoc.Plain({ pandoc.Str(
          "该块无表格 / 列表输出，以下为 SAS 运行日志（Log）") }) },
          pandoc.Attr("", { "sas-run-meta", "sas-autoprint" })))
        out:insert(pandoc.CodeBlock(text, pandoc.Attr("", { "sas-lst" })))
      end
    end
  end
  local up = string.rep("../", depth)
  for _, img in ipairs(meta.images or {}) do
    out:insert(pandoc.Para({ pandoc.Image({}, up .. "sas-output/" .. page .. "/" .. img,
      "", pandoc.Attr("", { "sas-img" })) }))
  end
  if #out == 0 then
    out:insert(pandoc.Para({ pandoc.Emph({ pandoc.Str("（无输出）") }) }))
  end
  return out
end

function Div(el)
  if not has_class(el, "sas-r") then return nil end

  local sas, r = pandoc.List(), pandoc.List()
  local in_r = false
  for _, b in ipairs(el.content) do
    if not in_r and is_r_block(b) then in_r = true end
    if in_r then r:insert(b) else sas:insert(b) end
  end

  local sas_title = el.attributes["sas-title"] or "SAS"
  local r_title   = el.attributes["r-title"] or "R (pharmaverse / NEST)"

  local r_code, r_out = split_r(r)

  -- side-by-side tab
  local col_sas = pandoc.Div(
    pandoc.List({ caption(sas_title, "sas-cap") }) .. clone_all(sas),
    pandoc.Attr("", { "column", "sas-col" }, { width = "50%" }))
  local col_r = pandoc.Div(
    pandoc.List({ caption(r_title, "r-cap") }) .. r_code,
    pandoc.Attr("", { "column", "r-col" }, { width = "50%" }))
  local side = pandoc.List({
    pandoc.Div({ col_sas, col_r }, pandoc.Attr("", { "columns", "sas-r-columns" }))
  })
  local hide_output = el.attributes["sas-output"] == "none"
  local sas_out = nil
  if not hide_output then sas_out = sas_output(sas) end
  if sas_out then
    if #r_out > 0 then
      local o_sas = pandoc.Div(
        pandoc.List({ caption("SAS 运行结果 / Output", "sas-out-cap") }) .. clone_all(sas_out),
        pandoc.Attr("", { "column", "sas-col" }, { width = "50%" }))
      local o_r = pandoc.Div(
        pandoc.List({ caption("R 运行结果 / Output", "out-cap") }) .. r_out,
        pandoc.Attr("", { "column", "r-col" }, { width = "50%" }))
      side:insert(pandoc.Div({ o_sas, o_r },
        pandoc.Attr("", { "columns", "sas-r-columns", "sas-r-output" })))
    else
      -- R side prints nothing: let the SAS output take the full row instead
      -- of leaving an empty "R 运行结果" column next to it
      local skip_only = #sas_out == 1 and sas_out[1].t == "Div"
        and has_class(sas_out[1], "sas-skip-note")
      local content = clone_all(sas_out)
      if not skip_only then
        content:insert(1, caption("SAS 运行结果 / Output", "sas-out-cap"))
      end
      side:insert(pandoc.Div(content,
        pandoc.Attr("", { "sas-r-output", "sas-only" })))
    end
  elseif #r_out > 0 then
    side:insert(pandoc.Div(
      pandoc.List({ caption("R 运行结果 / Output", "out-cap") }) .. r_out,
      pandoc.Attr("", { "sas-r-output" })))
  end

  local sas_tab = clone_all(sas)
  if sas_out then sas_tab:extend(sas_out) end

  local tabset_classes = { "panel-tabset", "sas-r-tabset" }
  if hide_output then tabset_classes[#tabset_classes + 1] = "sas-no-output" end

  -- must be a pandoc.List: newer Quarto calls tabs:map(...)
  local tabs = pandoc.List({
    quarto.Tab({ title = "并排对比 Side by side", content = side }),
    quarto.Tab({ title = "SAS", content = sas_tab }),
    quarto.Tab({ title = "R", content = r }),
  })

  return quarto.Tabset({
    level = 3,
    tabs = tabs,
    attr = pandoc.Attr(el.identifier, tabset_classes,
      { group = "sas-r" }),
  })
end
