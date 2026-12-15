local function format_chapter_number(chapter)
  return ('[%02d]'):format(tonumber(chapter))
end

local function remove_repeated_section_number(html)
  return (html:gsub('(<span class="header%-section%-number">%d+%.(%d+)</span>) (%d+)%. ',
    function(number, section, prefix)
      return number .. (section == prefix and ' ' or (' %s. '):format(prefix))
    end
  ))
end

-- Match the initial expansion Quarto applies when its scroll handler starts.
local function set_initial_toc_expansion(toc)
  local open_depth = tonumber(toc:match('data%-toc%-expanded="([^"]+)"')) or 1
  local lists, stack = {}, {}
  local active_link_end

  for first, tag, last in toc:gmatch('()(<[^>]+>)()') do
    if tag:match('^<a%s') then
      local classes = tag:match('%sclass="([^"]*)"') or ''
      if (' ' .. classes .. ' '):find(' active ', 1, true) then
        active_link_end = toc:find('</a>', last, true)
        for _, list in ipairs(stack) do
          list.active = true
        end
      end
    elseif tag:match('^<ul[%s>]') then
      local list = {
        first = first,
        last = last,
        depth = #stack + 1,
        active = active_link_end and toc:sub(active_link_end + 4, first - 1):match('^%s*$'),
      }
      lists[#lists + 1] = list
      stack[#stack + 1] = list
    elseif tag == '</ul>' then
      stack[#stack] = nil
    end
  end

  local parts, start = {}, 1
  for _, list in ipairs(lists) do
    local expanded = not (open_depth == -1 and list.depth > 1)
      and (list.depth <= open_depth or list.active)
    parts[#parts + 1] = toc:sub(start, list.first - 1)
    -- Quarto's TOC uses plain lists with no attributes other than the collapse class.
    parts[#parts + 1] = expanded and '<ul>' or '<ul class="collapse">'
    start = list.last
  end
  parts[#parts + 1] = toc:sub(start)
  return table.concat(parts)
end

-- fig-cap-location handles Quarto floats, but ordinary figures can still have bottom captions.
local function move_ordinary_figure_captions(html)
  return (html:gsub('(<figure class="figure">)(.-)(</figure>)', function(open, contents, close)
    local body, caption = contents:match('^(.-)(<figcaption%f[%s>][^>]*>.-</figcaption>)%s*$')
    if not body or not body:find('%S') then
      return open .. contents .. close
    end
    return open .. '\n' .. caption .. body .. close
  end))
end

local function bold_caption_number(caption)
  return (caption:gsub('^(%s*)([^<:&]+&nbsp;[%w.]+:)', '%1<strong>%2</strong>', 1))
end

local function caption_label(caption)
  return bold_caption_number(caption:match('^%s*(.-)%s*$'))
end

local function style_caption_numbers(html)
  for _, tag in ipairs({ 'figcaption', 'caption' }) do
    html = html:gsub('(<' .. tag .. '%f[%s>][^>]*>)([^<]+)', function(open, text)
      return open .. bold_caption_number(text)
    end)
  end
  return html
end

local function style_xref_previews(html)
  html = html:gsub('const processXRef = %(id, note%) => {',
    [[const processXRef = (id, note, href) => {
      const preview = window.renderBookXrefPreview?.(id, note, href);
      if (preview) return preview;]], 1)
  html = html:gsub('processXRef%(id, note%.cloneNode%(true%)%)', 'processXRef(id, note.cloneNode(true), url)')
  return (html:gsub('processXRef%(id, note%)', 'processXRef(id, note, url)'))
end

local function caption_youtube_players(html)
  return (html:gsub('(<div class="quarto%-video[^"]*">)(%s*<iframe[^>]*></iframe>%s*)(</div>)',
    function(open, player, close)
      if not player:find(' src="https://www.youtube.com/embed/', 1, true) then
        return open .. player .. close
      end
      open = open:gsub('^<div ', '<div data-book-video ', 1)
      local title = player:match(' title="([^"]*)"')
      if not title or not title:find('%S') then
        player = player:gsub(' title="[^"]*"', ' title="YouTube video player"', 1)
        return open .. player .. close
      end
      title = title:gsub('<', '&lt;'):gsub('>', '&gt;')
      return '<figure class="book-video"><figcaption>' .. title .. '</figcaption>'
        .. open .. player .. close .. '</figure>'
    end))
end

-- Quarto assigns listing numbers during rendering. Reuse the rendered caption
-- as the native details control so the number and inline markup stay in sync.
local function label_listing_folds(html)
  return (html:gsub('(<figure class="quarto%-float quarto%-float%-lst figure")>(.-)</figure>',
    function(figure, contents)
      local caption_id, caption, body = contents:match(
        '^%s*<figcaption[^>]* id="([^"]+)"[^>]*>(.-)</figcaption>(.*)$'
      )
      if not caption then
        body, caption_id, caption = contents:match(
          '^(.-)<figcaption[^>]* id="([^"]+)"[^>]*>(.-)</figcaption>%s*$'
        )
      end
      if not caption then
        return figure .. '>' .. contents .. '</figure>'
      end

      local described_by, details, code = body:match(
        '^%s*<div aria%-describedby="([^"]+)">%s*(<details[^>]* class="code%-fold"[^>]*>)%s*'
          .. '<summary>.-</summary>(.*)$'
      )
      if not details or described_by ~= caption_id then
        return figure .. '>' .. contents .. '</figure>'
      end

      return figure .. ' aria-labelledby="' .. caption_id .. '">\n<div>\n' .. details
        .. '\n<summary id="' .. caption_id .. '"><span>' .. caption_label(caption) .. '</span></summary>'
        .. code .. '</figure>'
    end))
end

-- Figures and tables put their caption in the output, after the code fold.
-- Use the adjacent caption as the fold label and retain it in the output for cross-references.
local function label_output_folds(html)
  local parts, start = {}, 1
  for summary_start, summary_end, output_start in html:gmatch(
    '<details[^>]* class="code%-fold"[^>]*>%s*()<summary>Source code</summary>().-</details>()'
  ) do
    -- Quarto wraps figures in an output div and a figure div, and table floats in one div.
    local classes, figure_start = html:match('^%s*<div[^>]* class="([^"]+)"[^>]*>%s*()', output_start)
    if classes and (classes == 'cell-output-display' or classes:match('^cell quarto%-float ')) then
      figure_start = html:match('^<div[^>]*>%s*()', figure_start) or figure_start
      local caption_start, caption = html:match(
        '^<figure[^>]*>%s*()<figcaption[^>]*>(.-)</figcaption>', figure_start
      )
      if caption and caption:find('%S') then
        local label = caption_label(caption):gsub('%s+id="[^"]*"', '')
        parts[#parts + 1] = html:sub(start, summary_start - 1)
        parts[#parts + 1] = '<summary><span>' .. label .. '</span></summary>'
        parts[#parts + 1] = html:sub(summary_end, caption_start + #'<figcaption' - 1)
        parts[#parts + 1] = ' data-caption-in-fold'
        start = caption_start + #'<figcaption'
      end
    end
  end
  parts[#parts + 1] = html:sub(start)
  return table.concat(parts)
end

local function move_sidebar_tools(sidebar, llms_href)
  local labels = { ['bi-github'] = '[.git]', ['bi-file-pdf'] = '[.pdf]' }
  local toolbar = ''
  sidebar = sidebar:gsub('<div class="sidebar%-tools%-main">(.-)</div>',
    function(tools)
      toolbar = tools:gsub('(<a%s[^>]*>)%s*<i class="bi (bi%-[%w%-]+)"></i>%s*</a>', function(link, icon)
        local label = labels[icon]
        if label then
          return link .. '<span class="book-sidebar-file">' .. label .. '</span></a>'
        end
      end)
      return ''
    end, 1
  )
  if llms_href then
    toolbar = toolbar .. '<a class="quarto-navigation-tool" href="' .. llms_href
      .. '" aria-label="LLM text index" title="LLM text index"><span class="book-sidebar-file">[llms.txt]</span></a>'
  end
  if toolbar:find('%S') then
    sidebar = sidebar:gsub('</nav>$', function()
      return '<div class="sidebar-tools-main">' .. toolbar .. '</div>\n</nav>'
    end, 1)
  end
  return sidebar
end

-- Quarto can emit the same repository action in both the TOC and the mobile footer.
local function move_source_link(html)
  local main_end = '</main> <!-- /main -->'
  if not html:find(main_end, 1, true) then
    return html
  end

  local source
  html = html:gsub('(<div class="toc%-actions[^"]*">%s*<ul[^>]*>)(.-)(</ul>%s*</div>)',
    function(open, items, close)
      items = items:gsub('<li>(<a%s[^>]*href="([^"]+)"[^>]*>.-</a>)</li>', function(link, href)
        if href:find('/blob/', 1, true) and not href:match('^https?://github%.dev/') then
          source = source or link
          return ''
        end
      end)
      return items:find('%S') and open .. items .. close or ''
    end
  )
  if source then
    html = html:gsub('</main> <!%-%- /main %-%->', function()
      return '<div class="book-page-source">' .. source .. '</div>\n' .. main_end
    end, 1)
  end
  return html
end

-- Quarto uses the same sidebar for desktop and the collapsible mobile menu.
-- Move the existing TOC so Quarto can still highlight sections while scrolling.
local function rewrite_navigation(html, llms_href)
  local start, stop = html:find('<nav id="quarto%-sidebar"[^>]*>.-</nav>')
  if not start then
    return html
  end

  local sidebar = html:sub(start, stop)
  if sidebar:find('data-book-navigation', 1, true) then
    return html
  end
  sidebar = sidebar:gsub('^(<nav id="quarto%-sidebar")', '%1 data-book-navigation="true"', 1)

  sidebar = move_sidebar_tools(sidebar, llms_href)

  local after_sidebar = html:sub(stop + 1)
  local first, last = after_sidebar:match(
    '<div id="quarto%-margin%-sidebar"[^>]*>%s*()<nav id="TOC"[^>]*>.-</nav>()'
  )
  if first then
    -- The two position captures delimit just the TOC, leaving the margin wrapper intact.
    local toc = remove_repeated_section_number(after_sidebar:sub(first, last - 1))
    toc = set_initial_toc_expansion(toc)
    local moved
    sidebar, moved = sidebar:gsub(
      '(<a%s+[^>]-class="sidebar%-item%-text sidebar%-link active"[^>]*>.-</a>%s*</div>)',
      function(active_item)
        return active_item .. '\n' .. toc
      end, 1
    )
    if moved > 0 then
      after_sidebar = after_sidebar:sub(1, first - 1) .. after_sidebar:sub(last)
    end
  end

  local before_sidebar = html:sub(1, start - 1)
  if sidebar:find('id="TOC"', 1, true) then
    before_sidebar = before_sidebar:gsub('(<body class=")', '%1book-toc-relocated ', 1)
  end

  after_sidebar = after_sidebar:gsub('<h[2-6][%s>][^<]*.-</h[2-6]>', remove_repeated_section_number)

  -- Use the same bracketed number and single space in every chapter label.
  local document = before_sidebar .. sidebar .. after_sidebar
  document = document:gsub('(<span class="chapter%-number">%d+</span>)&nbsp;%s*', '%1 ')
  return (document:gsub('(<span class="chapter%-number">)(%d+)(</span>)',
    function(open, chapter, close)
      return open .. format_chapter_number(chapter) .. close
    end
  ))
end

local function read_file(path)
  local file = assert(io.open(path, 'rb'))
  local contents = assert(file:read('*a'))
  assert(file:close())
  return contents
end

local function write_file(path, contents)
  local file = assert(io.open(path, 'wb'))
  assert(file:write(contents))
  assert(file:close())
end

local function format_search_index(path)
  local file = io.open(path, 'rb')
  if not file then
    return
  end
  local entries = pandoc.json.decode(assert(file:read('*a')))
  assert(file:close())

  local changed = false
  for _, entry in ipairs(entries) do
    -- Quarto separates a chapter number from its title with a nonbreaking space.
    local chapter, title = entry.title:match('^(%d+)\u{00a0}%s*(.+)$')
    if chapter then
      entry.title = format_chapter_number(chapter) .. ' ' .. title
      changed = true
    end
    local first_line, excerpt = entry.text:match('^([^\r\n]+)[\r\n]+%s*(%S.*)$')
    if first_line and first_line == entry.section then
      entry.text = excerpt
      changed = true
    end
  end
  if changed then
    write_file(path, pandoc.json.encode(entries) .. '\n')
  end
end

local function rewrite_page(html, llms_href)
  local updated = rewrite_navigation(move_source_link(html), llms_href)
  updated = move_ordinary_figure_captions(updated)
  updated = label_listing_folds(updated)
  updated = label_output_folds(updated)
  updated = style_caption_numbers(updated)
  updated = style_xref_previews(updated)
  updated = caption_youtube_players(updated)
  -- Quarto leaves the search placeholder blank because it displays an icon.
  return (updated:gsub('("search%-text%-placeholder":%s*)"",', '%1"Search",'))
end

local function relative_href(target, page)
  local page_dir = pandoc.path.directory(page)
  if not pandoc.path.is_absolute(page_dir) then
    page_dir = pandoc.path.join({pandoc.system.get_working_directory(), page_dir})
  end
  return pandoc.path.make_relative(target, page_dir, true)
end

local project_dir = os.getenv('QUARTO_PROJECT_DIR') or '.'
local output_dir = os.getenv('QUARTO_PROJECT_OUTPUT_DIR') or '.'
local config = read_file(pandoc.path.join({project_dir, '_quarto.yml'}))
local book = pandoc.read('---\n' .. config .. '\n---\n', 'markdown').meta.book
local llms_path = book and book['llms-txt'] == true and pandoc.path.join({output_dir, 'llms.txt'})

local output_list = os.getenv('QUARTO_USE_FILE_FOR_PROJECT_OUTPUT_FILES')
local outputs = output_list and output_list ~= '' and read_file(output_list)
    or os.getenv('QUARTO_PROJECT_OUTPUT_FILES') or ''

local rendered_html = false
for path in outputs:gmatch('[^\r\n]+') do
  if path:match('%.html$') then
    rendered_html = true
    local html = read_file(path)
    local llms_href = llms_path and relative_href(llms_path, path)
    local updated = rewrite_page(html, llms_href)
    if updated ~= html then
      write_file(path, updated)
    end
  end
end

if rendered_html then
  format_search_index(pandoc.path.join({output_dir, 'search.json'}))
end
