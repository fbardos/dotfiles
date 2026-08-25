-- custom lua code that supports
-- goto defintion for ref() and source() in dbt
-- 
-- When pressing gd inside a dbt model, neovim goes up
-- and searches for the models directory, then searching
-- for the model sql under the cursor.
--
-- When multiple files matches the search, pop up telescope
-- and show the options.
local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local M = {}

local function is_dir(path)
  return vim.fn.isdirectory(path) == 1
end

local function dirname(path)
  return vim.fn.fnamemodify(path, ":h")
end

local function basename(path)
  return vim.fn.fnamemodify(path, ":t")
end

local function path_join(...)
  return table.concat({ ... }, "/")
end

local function get_buffer_dir()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.loop.cwd()
  end
  return dirname(file)
end

local function find_models_dir()
  local dir = get_buffer_dir()

  while dir and dir ~= "/" do
    if basename(dir) == "models" and is_dir(dir) then
      return dir
    end

    local child_models = path_join(dir, "models")
    if is_dir(child_models) then
      return child_models
    end

    local parent = dirname(dir)
    if parent == dir then
      break
    end
    dir = parent
  end

  return nil
end

local function read_file(path)
  local lines = vim.fn.readfile(path)
  if not lines or vim.tbl_isempty(lines) then
    return ""
  end
  return table.concat(lines, "\n")
end

local function telescope_pick(paths, title)
  if #paths == 0 then
    return
  end

  if #paths == 1 then
    vim.cmd.edit(vim.fn.fnameescape(paths[1]))
    return
  end

  pickers.new({}, {
    prompt_title = title,
    finder = finders.new_table({
      results = paths,
    }),
    sorter = conf.generic_sorter({}),
    attach_mappings = function(prompt_bufnr, map)
      local open = function()
        local selection = action_state.get_selected_entry()
        if not selection then
          return
        end
        actions.close(prompt_bufnr)
        vim.cmd.edit(vim.fn.fnameescape(selection.value))
      end

      map("i", "<CR>", open)
      map("n", "<CR>", open)
      return true
    end,
  }):find()
end

local function find_ref_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1

  for s, quote, model, e in line:gmatch("()ref%((['\"])(.-)%2%)()") do
    if col >= s and col < e then
      return model
    end
  end

  return nil
end

local function find_source_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1

  for s, quote1, source_name, quote2, table_name, e in line:gmatch("()source%((['\"])(.-)%2%s*,%s*(['\"])(.-)%4%)()") do
    if col >= s and col < e then
      return source_name, table_name
    end
  end

  return nil, nil
end

local function goto_ref(model)
  local models_dir = find_models_dir()
  if not models_dir then
    vim.notify("Could not find a models directory above the current file", vim.log.levels.WARN)
    return true
  end

  local matches = vim.fn.globpath(models_dir, "**/" .. model .. ".sql", true, true)

  if not matches or vim.tbl_isempty(matches) then
    vim.notify("dbt ref target not found: " .. model, vim.log.levels.WARN)
    return true
  end

  telescope_pick(matches, "dbt ref: " .. model)
  return true
end

local function goto_source(source_name, table_name)
  local models_dir = find_models_dir()
  if not models_dir then
    vim.notify("Could not find a models directory above the current file", vim.log.levels.WARN)
    return true
  end

  local ymls = vim.fn.globpath(models_dir, "**/*.yml", true, true)
  local yamls = vim.fn.globpath(models_dir, "**/*.yaml", true, true)

  local candidates = {}
  for _, path in ipairs(ymls) do
    table.insert(candidates, path)
  end
  for _, path in ipairs(yamls) do
    table.insert(candidates, path)
  end

  local matches = {}
  for _, path in ipairs(candidates) do
    local content = read_file(path)

    local has_source = content:match("sources%s*:") and content:match("name%s*:%s*['\"]?" .. vim.pesc(source_name) .. "['\"]?")
    local has_table = content:match("tables%s*:") and content:match("name%s*:%s*['\"]?" .. vim.pesc(table_name) .. "['\"]?")

    if has_source and has_table then
      table.insert(matches, path)
    end
  end

  if vim.tbl_isempty(matches) then
    vim.notify(
      string.format("dbt source target not found: source('%s', '%s')", source_name, table_name),
      vim.log.levels.WARN
    )
    return true
  end

  telescope_pick(matches, string.format("dbt source: %s.%s", source_name, table_name))
  return true
end

function M.smart_gd()
  local model = find_ref_under_cursor()
  if model then
    return goto_ref(model)
  end

  local source_name, table_name = find_source_under_cursor()
  if source_name and table_name then
    return goto_source(source_name, table_name)
  end

  vim.cmd("normal! gd")
  return true
end

function M.setup()
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    pattern = { "*.sql", "*.sql.j2", "*.jinja", "*.j2" },
    callback = function(args)
      vim.keymap.set("n", "gd", function()
        require("dbt_goto").smart_gd()
      end, {
        buffer = args.buf,
        silent = true,
        desc = "dbt-aware gd",
      })
    end,
  })
end

return M
