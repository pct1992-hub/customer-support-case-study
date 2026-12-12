-- Table layout for the Word and PDF copies only (the HTML is left as it is).
-- kable's pipe tables carry fixed column widths taken from the longest text, which
-- squeezes short columns ("Team") until words break letter by letter.
-- PDF (Typst): widths are cleared so each column fits its content, and each table
--   caption is shown as a centred line above the table (Typst drops captions of
--   tables without a cross-reference label).
-- Word: widths are set from the longest word in each column, and cell text uses the
--   small "Table Text" style from word-tables.docx.
if FORMAT ~= "typst" and FORMAT ~= "docx" then
  return {}
end

local function longest_word(s)
  local best = 0
  for w in s:gmatch("[^%s]+") do
    best = math.max(best, utf8.len(w) or #w)
  end
  return best
end

local function cell_text(cell)
  -- non-breaking spaces stay inside words, as they do on the page
  return pandoc.utils.stringify(cell.contents)
end

local function word_widths(tbl)
  local n = #tbl.colspecs
  local need = {}
  for i = 1, n do need[i] = 4 end
  local function visit_row(row, is_header)
    for i, cell in ipairs(row.cells) do
      if i <= n then
        local t = cell_text(cell)
        local w = longest_word(t)
        if not is_header then
          w = math.max(w, math.min(utf8.len(t) or #t, 18))
        end
        need[i] = math.max(need[i], w + 1)
      end
    end
  end
  for _, row in ipairs(tbl.head.rows) do visit_row(row, true) end
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do visit_row(row, false) end
  end
  local total = 0
  for i = 1, n do total = total + need[i] end
  local widths = {}
  for i = 1, n do widths[i] = need[i] / total end
  return widths
end

local function style_cells(tbl)
  local function style_row(row)
    for _, cell in ipairs(row.cells) do
      -- Word gives Plain text in cells its own "Compact" style, so make it a paragraph
      local blocks = cell.contents:walk({ Plain = function(p) return pandoc.Para(p.content) end })
      cell.contents = { pandoc.Div(blocks, { ["custom-style"] = "Table Text" }) }
    end
  end
  for _, row in ipairs(tbl.head.rows) do style_row(row) end
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do style_row(row) end
  end
end

function Table(tbl)
  if FORMAT == "docx" then
    local widths = word_widths(tbl)
    for i, cs in ipairs(tbl.colspecs) do
      tbl.colspecs[i] = { cs[1], widths[i] }
    end
    style_cells(tbl)
    return tbl
  end
  for i, cs in ipairs(tbl.colspecs) do
    tbl.colspecs[i] = { cs[1], nil }
  end
  local long = tbl.caption and tbl.caption.long
  if long == nil or #long == 0 then
    return tbl
  end
  local caption = pandoc.Plain({})
  caption.content:insert(pandoc.RawInline("typst",
    "#block(width: 100%, above: 1.2em, below: 0.6em)[#align(center)[#text(size: 9pt, fill: luma(70))["))
  caption.content:extend(pandoc.utils.blocks_to_inlines(long))
  caption.content:insert(pandoc.RawInline("typst", "]]]"))
  tbl.caption.long = pandoc.Blocks({})
  return { caption, tbl }
end
