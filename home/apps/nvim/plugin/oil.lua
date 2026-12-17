-- Oil file explorer configuration.

local border = "rounded"

---Open a new tmux window in the directory under the cursor.
local function open_tmux_window()
  if vim.env.TMUX == nil then
    vim.notify("oil: not running inside tmux", vim.log.levels.WARN)
    return
  end

  local oil = require("oil")
  local dir = oil.get_current_dir()
  if dir == nil then
    vim.notify("oil: current buffer has no local directory", vim.log.levels.WARN)
    return
  end

  local entry = oil.get_cursor_entry()
  if entry ~= nil and entry.type == "directory" then
    dir = vim.fs.joinpath(dir, entry.name)
  end

  local result = vim.system({ "tmux", "new-window", "-c", dir }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify("oil: tmux new-window failed: " .. (result.stderr or ""), vim.log.levels.ERROR)
  end
end

require("oil").setup({
  default_file_explorer = true,
  columns = {
    "icon",
    "permissions",
  },
  -- Buffer-local options to use for oil buffers
  buf_options = {
    buflisted = false,
    bufhidden = "hide",
  },
  -- Window-local options to use for oil buffers
  win_options = {
    wrap = false,
    signcolumn = "no",
    cursorcolumn = false,
    foldcolumn = "0",
    spell = false,
    list = false,
    conceallevel = 3,
    concealcursor = "nvic",
  },
  -- Send deleted files to the trash instead of permanently deleting them (:help oil-trash)
  delete_to_trash = false,
  -- Skip the confirmation popup for simple operations (:help oil.skip_confirm_for_simple_edits)
  skip_confirm_for_simple_edits = false,
  -- Selecting a new/moved/renamed file or directory will prompt you to save changes first
  prompt_save_on_select_new_entry = true,
  -- Oil will automatically delete hidden buffers after this delay
  cleanup_delay_ms = 2000,
  lsp_file_methods = {
    enabled = true,
    timeout_ms = 1000,
    -- Set to true to autosave buffers that are updated with LSP willRenameFiles
    -- Set to "unmodified" to only save unmodified buffers
    autosave_changes = false,
  },
  -- Constrain the cursor to the editable parts of the oil buffer
  constrain_cursor = "editable",
  -- Set to true to watch the filesystem for changes and reload oil
  watch_for_changes = true,
  keymaps = {
    ["g?"] = { "actions.show_help", mode = "n" },
    ["<CR>"] = "actions.select",
    ["<leader>wv"] = { "actions.select", opts = { vertical = true } },
    ["<leader>w|"] = { "actions.select", opts = { vertical = true } },
    ["<leader>ws"] = { "actions.select", opts = { horizontal = true } },
    ["<leader>w-"] = { "actions.select", opts = { horizontal = true } },
    ["<leader>wt"] = { open_tmux_window, mode = "n", desc = "open tmux window in directory" },
    ["<C-c>"] = { "actions.close", mode = "n" },
    ["<C-r>"] = "actions.refresh",
    ["-"] = { "actions.parent", mode = "n" },
    ["_"] = { "actions.open_cwd", mode = "n" },
    ["`"] = { "actions.cd", mode = "n" },
    ["gs"] = { "actions.change_sort", mode = "n" },
    ["gx"] = "actions.open_external",
    ["g."] = { "actions.toggle_hidden", mode = "n" },
  },
  use_default_keymaps = false,
  view_options = {
    show_hidden = true,
    is_hidden_file = function(name, bufnr)
      local m = name:match("^%.")
      return m ~= nil
    end,
    is_always_hidden = function(name, _)
      return vim.tbl_contains(
        { ".devbox", ".direnv", ".git", ".jj", ".jujutsu", "node_modules", "result", "tags" },
        name
      )
    end,
    -- Sort file names with numbers in a more intuitive order for humans.
    natural_order = "fast",
    case_insensitive = false,
    sort = {
      { "type", "asc" },
      { "name", "asc" },
    },
  },
  -- Extra arguments to pass to SCP when moving/copying files over SSH
  extra_scp_args = {},
  -- EXPERIMENTAL support for performing file operations with git
  git = {
    -- Return true to automatically git add/mv/rm files
    add = function(_)
      return false
    end,
    mv = function(_, _)
      return false
    end,
    rm = function(_)
      return false
    end,
  },
  -- Configuration for the floating window in oil.open_float
  float = {
    border = border,
  },
  -- Configuration for the floating action confirmation window
  confirmation = {
    border = border,
  },
  -- Configuration for the floating progress window
  progress = {
    border = border,
  },
  -- Configuration for the floating SSH window
  ssh = {
    border = border,
  },
  -- Configuration for the floating keymaps help window
  keymaps_help = {
    border = border,
  },
})
