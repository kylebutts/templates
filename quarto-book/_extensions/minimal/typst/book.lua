local appendix_started = false
local part_number = 0
local chapter_files = {}

local callout_markers = {
  note = "[i]",
  tip = "[i]",
  caution = "[!]",
  warning = "[!]",
  important = "[!]",
}

local function wrap_typst(blocks, opening)
  blocks:insert(1, pandoc.RawBlock("typst", opening))
  blocks:insert(pandoc.RawBlock("typst", "]"))
  return blocks
end

local function write_typst(block)
  return pandoc.write(pandoc.Pandoc({block}), "typst"):gsub("%s+$", "")
end

local function part_heading(header, depth, number)
  local title = write_typst(pandoc.Plain(header.content))
  local prefix = number and ("Part %d: "):format(number) or ""
  return pandoc.RawBlock("typst", ("#book-part(depth: %d)[%s%s]"):format(depth, prefix, title))
end

local function is_title_block(block)
  return block and block.t == "CodeBlock" and block.classes:includes("quarto-title-block")
end

local function chapter_metadata(block)
  return wrap_typst(pandoc.Blocks({block}), "#book-chapter-meta[")
end

local function chapter_openings(blocks)
  local result = pandoc.Blocks({})
  local i = 1
  while i <= #blocks do
    local block = blocks[i]
    if block.t == "Header" and block.attributes["minimal-chapter-opening"] then
      block.attributes["minimal-chapter-opening"] = nil
      result:insert(pandoc.RawBlock("typst", "#book-chapter["))
      result:insert(block)
      if is_title_block(blocks[i + 1]) then
        i = i + 1
        result:extend(chapter_metadata(blocks[i]))
      end
      result:insert(pandoc.RawBlock("typst", "]"))
    elseif is_title_block(block) then
      local meta = pandoc.read(block.text, "markdown").meta
      if meta.subtitle or meta.author or meta.date or meta.abstract then
        result:extend(chapter_metadata(block))
      else
        result:insert(block)
      end
    else
      result:insert(block)
    end
    i = i + 1
  end
  return result
end

return quarto.utils.combineFilters({
  quarto.utils.file_metadata_filter(),
  {
    Pandoc = function(doc)
      local has_refs = false
      doc = doc:walk({
        Blocks = chapter_openings,
        Div = function(div)
          if div.identifier == "refs" then
            has_refs = true
            div.content:insert(pandoc.RawBlock("typst", "#book-references"))
            return div
          end
        end,
      })
      if has_refs then
        doc.meta["minimal-refs"] = true
      end
      return doc
    end,
    Callout = function(callout, block)
      local marker = callout.icon and callout_markers[callout.type]
      if callout.icon and callout.attr.classes:includes("question") then
        marker = "[?]"
      end
      local simple = callout.appearance == "simple"
      return {
        pandoc.RawBlock("typst", "#[\n#set text(weight: \"bold\")\n#let callout = book-callout.with(" ..
          "marker: " .. (marker and string.format("%q", marker) or "none") ..
          ", simple: " .. tostring(simple) ..
          ", transparent: " .. tostring(simple and not callout.icon) .. ")"),
        block,
        pandoc.RawBlock("typst", "]"),
      }, false
    end,
    Div = function(div)
      if div.classes:includes("book-video-print") then
        local body = div.content
        local title = write_typst(body:remove(1))
        return wrap_typst(body, "#book-video([" .. title .. "])[")
      end
      if div.classes:includes("cell") and #div.content > 1 then
        local contents = pandoc.Blocks({})
        for i, block in ipairs(div.content) do
          if i < #div.content and block.t == "CodeBlock" and block.classes:includes("cell-code") then
            contents:extend(wrap_typst(pandoc.Blocks({block}), "#book-cell-source["))
          else
            contents:insert(block)
          end
        end
        return wrap_typst(contents, "#book-cell[")
      end
      if div.classes:includes("cell-output-display") and #div.content == 1 then
        local output = div.content[1]
        if output.t == "Table" and #output.caption.long == 0 then
          return wrap_typst(div.content, "#book-panel[\n#show table: it => pad(x: 9pt, y: 8pt, align(center, it))")
        end
        if output.t == "Para" and #output.content == 1 and output.content[1].t == "Image" then
          return wrap_typst(div.content, "#book-panel[\n#show image: it => pad(x: 9pt, y: 8pt, align(center, it))")
        end
      end
    end,
    Header = function(header)
      local state = quarto.doc.file_metadata()
      local file = state and state.file
      if not file or header.level ~= 1 then
        return
      end

      local depth = tonumber(file.bookItemDepth) or 0
      if file.bookItemType == "part" then
        part_number = part_number + 1
        return part_heading(header, depth, part_number)
      end

      local blocks = pandoc.Blocks({})
      if file.bookItemFile and not chapter_files[file.bookItemFile] then
        chapter_files[file.bookItemFile] = true
        blocks:insert(pandoc.RawBlock("typst", ("#book-part-depth.update(%d)"):format(depth)))
        if not header.classes:includes("unnumbered") then
          header.attributes["minimal-chapter-opening"] = "true"
        end
      end

      if file.bookItemType == "appendix" and not appendix_started then
        appendix_started = true
        blocks:insert(pandoc.RawBlock("typst", "#in-appendix.update(true)\n#counter(heading).update(0)"))
        if header.classes:includes("unnumbered") then
          header = part_heading(header, depth)
        end
      end
      blocks:insert(header)
      return blocks
    end,
  },
})
