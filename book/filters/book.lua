-- Pandoc filter for the Veil manual.
-- 1. ```{.lean include="path" from="text" to="text" lines="a-b"}``` pulls code from a real file.
-- 2. ::: tip / warning / key ::: become titled callout boxes (title in words, not only color).
-- 3. For EPUB, Veil's emoji marks become plain glyphs that e-reader fonts have.

local base = "."

local function read_lines(path)
  local f = io.open(base .. "/" .. path, "r")
  if not f then error("include: cannot open " .. path) end
  local t = {}
  for l in f:lines() do t[#t + 1] = l end
  f:close()
  return t
end

local function slice(lines, a, b)
  local out = {}
  for i = a, b do out[#out + 1] = lines[i] end
  -- drop trailing blank lines
  while #out > 0 and out[#out]:match("^%s*$") do table.remove(out) end
  return table.concat(out, "\n")
end

local function find(lines, text, start)
  for i = start, #lines do
    if lines[i]:find(text, 1, true) then return i end
  end
  error("include: '" .. text .. "' not found")
end

local is_epub = FORMAT:match("epub") ~= nil

local function epub_marks(s)
  if not is_epub then return s end
  return (s:gsub("✅", "✓"):gsub("❌", "✗"))
end

function CodeBlock(el)
  local inc = el.attributes["include"]
  if inc then
    local lines = read_lines(inc)
    local a, b = 1, #lines
    if el.attributes["lines"] then
      local x, y = el.attributes["lines"]:match("(%d+)%-(%d+)")
      a, b = tonumber(x), tonumber(y)
    end
    if el.attributes["from"] then a = find(lines, el.attributes["from"], 1) end
    if el.attributes["to"] then b = find(lines, el.attributes["to"], a) end
    el.text = slice(lines, a, b)
    el.attributes["include"] = nil
    el.attributes["lines"] = nil
    el.attributes["from"] = nil
    el.attributes["to"] = nil
  end
  el.text = epub_marks(el.text)
  return el
end

-- Desktop PDF (-M desktop=true): set in the first pass below.
local desktop = false
-- Figure sizes in the chapters are tuned for the Kindle page (5.36 in text width).
-- On the desktop page, keep about the same physical size: a % width becomes inches,
-- and every size shrinks a little so figures do not dominate a Letter page.
local KINDLE_TEXT_WIDTH_IN = 5.36
local DESKTOP_SCALE = 0.9

local function desktop_size(v)
  local pct = v:match("^([%d.]+)%%$")
  if pct then return string.format("%.2fin", tonumber(pct) / 100 * KINDLE_TEXT_WIDTH_IN * DESKTOP_SCALE) end
  local inch = v:match("^([%d.]+)in$")
  if inch then return string.format("%.2fin", tonumber(inch) * DESKTOP_SCALE) end
  return v
end

-- EPUB: let CSS size images to the screen; fixed sizes are for the PDF page.
function Image(el)
  if is_epub then
    el.attributes["width"] = nil
    el.attributes["height"] = nil
  elseif desktop then
    for _, k in ipairs({ "width", "height" }) do
      if el.attributes[k] then el.attributes[k] = desktop_size(el.attributes[k]) end
    end
  end
  return el
end

function Code(el)
  el.text = epub_marks(el.text)
  if FORMAT:match("typst") then
    local s = el.text:gsub("\\", "\\\\"):gsub('"', '\\"')
    return pandoc.RawInline("typst", '#icode("' .. s .. '")')
  end
  return el
end

local titles = { tip = "Tip", warning = "Watch out", key = "Key idea", note = "Note" }
local marks = { tip = "✓", warning = "!", key = "★", note = "i" }

function Div(el)
  local kind
  for _, c in ipairs(el.classes) do
    if titles[c] then kind = c end
  end
  if not kind then return nil end
  local title = el.attributes["title"] or titles[kind]
  if FORMAT:match("typst") then
    local blocks = { pandoc.RawBlock("typst", '#callout("' .. kind .. '", [' .. marks[kind] .. " " .. title .. "])[") }
    for _, b in ipairs(el.content) do blocks[#blocks + 1] = b end
    blocks[#blocks + 1] = pandoc.RawBlock("typst", "]")
    return blocks
  end
  local head = pandoc.Para({ pandoc.Strong({ pandoc.Str(marks[kind] .. " " .. title) }) })
  head = pandoc.Div({ head }, pandoc.Attr("", { "callout-title" }))
  table.insert(el.content, 1, head)
  el.classes = { "callout", kind }
  return el
end

return {
  { Meta = function(m) desktop = m.desktop == true or pandoc.utils.stringify(m.desktop or "") == "true" end },
  { CodeBlock = CodeBlock, Code = Code, Image = Image, Div = Div },
}
