-- Disable netrw before loading plugins (recommended by nvim-tree.lua)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

vim.opt.number = true
vim.opt.termguicolors = true
vim.opt.swapfile = false
vim.keymap.set("i", "jj", "<Esc>", { desc = "Exit insert mode" })
vim.keymap.set("t", "<C-[>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focus Left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focus Down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focus Up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus Right" })
vim.keymap.set("n", "<Space>l", "<Cmd>nohlsearch|diffupdate|normal! <C-L><CR>", { desc = "Clear search highlight and redraw" })

require("lazy").setup({
  {
    "nvimdev/dashboard-nvim",
    event = "VimEnter",
    dependencies = { { "nvim-tree/nvim-web-devicons" } },
    config = function()
      require("dashboard").setup({
        theme = "hyper",
        config = {
          week_header = {
            enable = true,
          },
        },
      })
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      explorer = { enabled = false },
      picker = { enabled = true },
    },
    keys = {
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Snacks find files" },
      { "<leader>fg", function() Snacks.picker.grep() end, desc = "Snacks live grep" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Snacks buffers" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Snacks help tags" },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    enabled = false,
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    lazy = false,
    config = function()
      vim.keymap.set("n", "<leader>e", "<cmd>Neotree toggle<cr>", { desc = "Toggle Neo-tree" })
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<Space>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle NvimTree" },
      { "<Space>E", "<cmd>NvimTreeFindFile<CR>", desc = "Find current file in NvimTree" },
    },
    config = function()
      local function nvim_tree_on_attach(bufnr)
        local api = require("nvim-tree.api")
        api.config.mappings.default_on_attach(bufnr)

        pcall(vim.keymap.del, { "n", "x" }, "c", { buffer = bufnr })
        pcall(vim.keymap.del, "n", "<C-k>", { buffer = bufnr })

        local function opts(desc)
          return {
            desc = "nvim-tree: " .. desc,
            buffer = bufnr,
            noremap = true,
            silent = true,
            nowait = true,
          }
        end

        vim.keymap.set("n", "i", api.node.show_info_popup, opts("Info"))

        local function get_target_dir()
          local node = api.tree.get_node_under_cursor()
          if not node or not node.absolute_path then
            return vim.fn.getcwd()
          end
          if node.type == "directory" then
            return node.absolute_path
          end
          return vim.fn.fnamemodify(node.absolute_path, ":h")
        end

        local function walk_visible_nodes(nodes, fn)
          for _, node in ipairs(nodes or {}) do
            fn(node)
            if node.type == "directory" and node.open and node.nodes then
              walk_visible_nodes(node.nodes, fn)
            end
          end
        end

        local function open_fzf_float(cmd, on_select)
          local width = math.floor(vim.o.columns * 0.8)
          local height = math.floor(vim.o.lines * 0.8)
          local buf = vim.api.nvim_create_buf(false, true)
          local win = vim.api.nvim_open_win(buf, true, {
            relative = "editor",
            width = width,
            height = height,
            row = math.floor((vim.o.lines - height) / 2),
            col = math.floor((vim.o.columns - width) / 2),
            style = "minimal",
            border = "rounded",
          })
          local tmp = vim.fn.tempname()
          vim.fn.termopen({ "sh", "-c", cmd .. " > " .. vim.fn.shellescape(tmp) }, {
            on_exit = function(_, code)
              vim.schedule(function()
                if vim.api.nvim_win_is_valid(win) then
                  vim.api.nvim_win_close(win, true)
                end
                if vim.api.nvim_buf_is_valid(buf) then
                  vim.api.nvim_buf_delete(buf, { force = true })
                end
                if code == 0 and vim.fn.filereadable(tmp) == 1 then
                  local lines = vim.fn.readfile(tmp)
                  if lines[1] and lines[1] ~= "" then
                    on_select(lines[1])
                  end
                end
                pcall(vim.fn.delete, tmp)
              end)
            end,
          })
          vim.cmd("startinsert")
        end

        local function get_visual_range_nodes()
          local l1 = vim.fn.line("v")
          local l2 = vim.fn.line(".")
          if l1 > l2 then
            l1, l2 = l2, l1
          end
          local nodes = {}
          local seen = {}
          for l = l1, l2 do
            vim.api.nvim_win_set_cursor(0, { l, 0 })
            local node = api.tree.get_node_under_cursor()
            if node and node.absolute_path and not seen[node.absolute_path] then
              seen[node.absolute_path] = true
              table.insert(nodes, node)
            end
          end
          return nodes
        end

        -- Navigation
        vim.keymap.set("n", "h", api.node.navigate.parent_close, opts("Collapse or Parent"))
        vim.keymap.set("n", "l", function()
          local node = api.tree.get_node_under_cursor()
          if not node then
            return
          end
          if node.type == "directory" then
            if not node.open then
              api.node.open.edit(node)
            elseif node.nodes and #node.nodes > 0 then
              vim.cmd("normal! j")
            end
          else
            api.node.open.preview(node)
          end
        end, opts("Enter, Expand or Preview"))

        -- File Operations
        vim.keymap.set("n", "a", api.fs.create, opts("Create"))
        vim.keymap.set("n", "A", function()
          local base_dir = get_target_dir()
          local buf = vim.api.nvim_create_buf(false, true)
          vim.api.nvim_buf_set_name(buf, "nvimtree://bulk-create-" .. vim.uv.hrtime())
          vim.bo[buf].buftype = "acwrite"
          vim.bo[buf].bufhidden = "wipe"
          vim.bo[buf].swapfile = false
          vim.bo[buf].modifiable = true

          local width = math.max(50, math.floor(vim.o.columns * 0.5))
          local height = math.max(12, math.floor(vim.o.lines * 0.4))
          vim.api.nvim_open_win(buf, true, {
            relative = "editor",
            width = width,
            height = height,
            row = math.floor((vim.o.lines - height) / 2),
            col = math.floor((vim.o.columns - width) / 2),
            style = "minimal",
            border = "rounded",
            title = " Bulk Create: " .. vim.fn.fnamemodify(base_dir, ":~") .. " ",
            title_pos = "center",
          })

          local function mkdir_p(dir)
            if not dir or dir == "" then
              return true
            end
            local st = vim.uv.fs_stat(dir)
            if st then
              return st.type == "directory"
            end
            local parent = vim.fs.dirname(dir)
            if parent and parent ~= dir then
              if not mkdir_p(parent) then
                return false
              end
            end
            return vim.uv.fs_mkdir(dir, 493) ~= nil
          end

          vim.api.nvim_create_autocmd("BufWriteCmd", {
            buffer = buf,
            once = true,
            callback = function()
              local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
              local created, skipped = 0, 0
              for _, raw in ipairs(lines) do
                local item = raw:gsub("\r$", ""):match("^%s*(.-)%s*$")
                if item ~= "" then
                  local is_dir = item:sub(-1) == "/"
                  local rel = item:gsub("^/+", ""):gsub("/+$", "")
                  if rel ~= "" then
                    local full = base_dir .. "/" .. rel
                    if is_dir then
                      if not vim.uv.fs_stat(full) then
                        if mkdir_p(full) then
                          created = created + 1
                        end
                      else
                        skipped = skipped + 1
                      end
                    else
                      if mkdir_p(vim.fs.dirname(full)) then
                        if vim.uv.fs_stat(full) then
                          skipped = skipped + 1
                        else
                          local fd = vim.uv.fs_open(full, "wx", 420)
                          if fd then
                            vim.uv.fs_close(fd)
                            created = created + 1
                          else
                            skipped = skipped + 1
                          end
                        end
                      end
                    end
                  end
                end
              end
              vim.bo[buf].modified = false
              vim.schedule(function()
                api.tree.reload()
                vim.notify(string.format("Bulk Create: %d creados, %d omitidos", created, skipped))
              end)
            end,
          })

          vim.cmd("startinsert")
        end, opts("Bulk Create"))
        vim.keymap.set("n", "r", api.fs.rename, opts("Rename"))
        vim.keymap.set({ "n", "x" }, "y", api.fs.copy.node, opts("Copy"))
        vim.keymap.set({ "n", "x" }, "x", api.fs.cut, opts("Cut"))
        vim.keymap.set("n", "p", api.fs.paste, opts("Paste"))
        vim.keymap.set("n", "Y", api.fs.clear_clipboard, opts("Cancel Copy/Cut"))
        vim.keymap.set("n", "X", api.fs.clear_clipboard, opts("Cancel Copy/Cut"))
        vim.keymap.set("n", "d", function()
          if #api.marks.list() > 0 then
            api.marks.bulk.trash()
          else
            api.fs.trash()
          end
        end, opts("Move to Trash"))
        vim.keymap.set("x", "d", api.fs.trash, opts("Move to Trash"))
        vim.keymap.set("n", "D", function()
          if #api.marks.list() > 0 then
            api.marks.bulk.delete()
          else
            api.fs.remove()
          end
        end, opts("Permanent Delete"))
        vim.keymap.set("x", "D", api.fs.remove, opts("Permanent Delete"))
        vim.keymap.set("n", ".", api.filter.dotfiles.toggle, opts("Toggle Hidden Files"))

        -- Copy Information
        vim.keymap.set({ "n", "x" }, "cc", api.fs.copy.absolute_path, opts("Copy Complete Path"))
        vim.keymap.set("n", "cd", function()
          local dir = get_target_dir()
          vim.fn.setreg("+", dir)
          vim.fn.setreg("\"", dir)
          vim.notify("Copied directory: " .. dir)
        end, opts("Copy Directory"))
        vim.keymap.set("n", "cf", api.fs.copy.filename, opts("Copy Filename"))
        vim.keymap.set("n", "cn", api.fs.copy.basename, opts("Copy Name (no ext)"))
        vim.keymap.set("n", "cr", api.fs.copy.relative_path, opts("Copy Relative Path"))

        -- Search and Filtering
        vim.keymap.set("n", "f", api.filter.live.start, opts("Filter"))
        vim.keymap.set("n", "s", function()
          Snacks.picker.files({ cwd = get_target_dir() })
        end, opts("Search by Filename"))
        vim.keymap.set("n", "S", function()
          Snacks.picker.grep({ cwd = get_target_dir() })
        end, opts("Search by Content"))
        vim.keymap.set("n", "z", function()
          local dir = get_target_dir()
          open_fzf_float("cd " .. vim.fn.shellescape(dir) .. " && fzf", function(rel)
            local full = dir .. "/" .. rel
            if vim.fn.isdirectory(full) == 1 then
              api.tree.change_root(full)
            else
              api.tree.find_file({ buf = full, open = true, focus = true })
            end
          end)
        end, opts("Fuzzy Navigation (fzf)"))
        vim.keymap.set("n", "Z", function()
          open_fzf_float("zoxide query -l | fzf", function(dir)
            if vim.fn.isdirectory(dir) == 1 then
              api.tree.change_root(dir)
            end
          end)
        end, opts("Directory Navigation (zoxide)"))

        -- Selection
        vim.keymap.set({ "n", "x" }, "<Space>", api.marks.toggle, opts("Toggle Selection"))
        vim.keymap.set("n", "v", "V", opts("Select Range"))
        vim.keymap.set("x", "v", function()
          local nodes = get_visual_range_nodes()
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
          for _, node in ipairs(nodes) do
            if not api.marks.get(node) then
              api.marks.toggle(node)
            end
          end
        end, opts("Select Range"))
        vim.keymap.set("n", "V", "V", opts("Deselect Range"))
        vim.keymap.set("x", "V", function()
          local nodes = get_visual_range_nodes()
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
          for _, node in ipairs(nodes) do
            if api.marks.get(node) then
              api.marks.toggle(node)
            end
          end
        end, opts("Deselect Range"))
        vim.keymap.set("n", "<C-a>", function()
          walk_visible_nodes(api.tree.get_nodes(), function(node)
            if not api.marks.get(node) then
              api.marks.toggle(node)
            end
          end)
        end, opts("Select All"))
        vim.keymap.set("n", "<C-r>", function()
          walk_visible_nodes(api.tree.get_nodes(), function(node)
            api.marks.toggle(node)
          end)
        end, opts("Invert Selection"))
        vim.keymap.set("n", "<Esc>", api.marks.clear, opts("Cancel Selection"))

        -- Native NvimTree Operations
        vim.keymap.set("n", "<Tab>", api.node.open.preview, opts("Preview File"))
        vim.keymap.set("n", "o", api.node.open.edit, opts("Open File"))
        vim.keymap.set("n", "<CR>", api.node.open.edit, opts("Open File"))
        vim.keymap.set("n", "<C-v>", api.node.open.vertical, opts("Open Vertical Split"))
        vim.keymap.set("n", "<C-x>", api.node.open.horizontal, opts("Open Horizontal Split"))
        vim.keymap.set("n", "<C-t>", api.node.open.tab, opts("Open New Tab"))
        vim.keymap.set("n", "E", api.tree.expand_all, opts("Expand All"))
        vim.keymap.set("n", "W", api.tree.collapse_all, opts("Collapse All"))
        vim.keymap.set("n", "R", api.tree.reload, opts("Refresh"))
        vim.keymap.set("n", "<F1>", api.tree.toggle_help, opts("Help"))
        vim.keymap.set("n", "q", api.tree.close, opts("Close Explorer"))
      end

      require("nvim-tree").setup({
        on_attach = nvim_tree_on_attach,
        hijack_netrw = true,
        sync_root_with_cwd = true,
        view = {
          width = 32,
          side = "left",
          number = true,
          relativenumber = true,
        },
        renderer = {
          group_empty = true,
          highlight_git = true,
          icons = {
            show = {
              file = true,
              folder = true,
              folder_arrow = true,
              git = true,
            },
          },
        },
        git = {
          enable = true,
          ignore = false,
        },
        filters = {
          dotfiles = false,
        },
      })
    end,
  },
  {
    "mikavilpas/yazi.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
    },
    keys = {
      {
        "<Space>y",
        mode = { "n", "v" },
        "<cmd>Yazi<cr>",
        desc = "Open yazi at the current file",
      },
      {
        "<Space>Y",
        "<cmd>Yazi cwd<cr>",
        desc = "Open yazi in nvim's working directory",
      },
      {
        "<C-Up>",
        "<cmd>Yazi toggle<cr>",
        desc = "Resume the last yazi session",
      },
    },
    opts = {
      open_for_directories = false,
      keymaps = {
        show_help = "<f1>",
      },
    },
  },
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
    build = false,
    config = function()
      local function set_transparent_bg()
        local groups = {
          "Normal",
          "NormalNC",
          "NormalFloat",
          "FloatBorder",
          "SignColumn",
          "LineNr",
          "FoldColumn",
          "Folded",
          "EndOfBuffer",
          "VertSplit",
          "WinSeparator",
          "StatusLine",
          "StatusLineNC",
          "SnacksPicker",
          "SnacksPickerBorder",
          "SnacksPickerInput",
          "SnacksPickerList",
          "SnacksPickerPreview",
          "NvimTreeNormal",
          "NvimTreeNormalNC",
          "NvimTreeNormalFloat",
          "NvimTreeEndOfBuffer",
          "NvimTreeWinSeparator",
        }
        for _, group in ipairs(groups) do
          local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
          hl.bg = "none"
          hl.ctermbg = "none"
          vim.api.nvim_set_hl(0, group, hl)
        end
      end

      local function set_cyberpunk_highlights()
        -- Terminal ANSI palette from WezTerm
        local term_colors = {
          "#07090F", "#E60000", "#00C853", "#FFB800",
          "#0077FF", "#6A00FF", "#00C8FF", "#9AA4B2",
          "#5C677D", "#FF1E1E", "#00FF41", "#FFE600",
          "#00A6FF", "#8F00FF", "#00F0FF", "#FFFFFF",
        }
        for i, hex in ipairs(term_colors) do
          vim.g["terminal_color_" .. (i - 1)] = hex
        end

        local highlights = {
          -- Base UI (WezTerm + ble.sh)
          Normal = { fg = "#E6E9EF" },
          NormalNC = { fg = "#9AA4B2" },
          Cursor = { fg = "#07090F", bg = "#00F0FF" },
          CursorLine = { bg = "#101624" },
          CursorColumn = { bg = "#101624" },
          CursorLineNr = { fg = "#00F0FF", bold = true },
          LineNr = { fg = "#5C677D" },
          Visual = { fg = "#FFFFFF", bg = "#1B263B" },
          Search = { fg = "#07090F", bg = "#FFE600", bold = true },
          IncSearch = { fg = "#07090F", bg = "#00F0FF", bold = true },
          CurSearch = { fg = "#07090F", bg = "#00F0FF", bold = true },
          MatchParen = { fg = "#00F0FF", bg = "#1B263B", bold = true },
          FloatBorder = { fg = "#00C8FF" },
          WinSeparator = { fg = "#1B263B" },
          VertSplit = { fg = "#1B263B" },
          Pmenu = { fg = "#E6E9EF", bg = "#0B101B" },
          PmenuSel = { fg = "#FFFFFF", bg = "#1B263B", bold = true },
          PmenuSbar = { bg = "#07090F" },
          PmenuThumb = { bg = "#00C8FF" },
          Directory = { fg = "#00D9FF" },
          Title = { fg = "#00F0FF", bold = true },
          NonText = { fg = "#5C677D" },
          SpecialKey = { fg = "#5C677D" },
          Whitespace = { fg = "#5C677D" },
          Folded = { fg = "#747B95" },

          -- Syntax (ble.sh + WezTerm Cyberpunk)
          Comment = { fg = "#747B95", italic = true },
          String = { fg = "#FCEE09" },
          Character = { fg = "#FCEE09" },
          Number = { fg = "#FFB800" },
          Float = { fg = "#FFB800" },
          Boolean = { fg = "#FFB800" },
          Constant = { fg = "#8F00FF" },
          Identifier = { fg = "#00D9FF" },
          Function = { fg = "#00FF9F" },
          Statement = { fg = "#8F00FF", bold = true },
          Conditional = { fg = "#8F00FF", bold = true },
          Repeat = { fg = "#8F00FF", bold = true },
          Keyword = { fg = "#8F00FF", bold = true },
          Operator = { fg = "#FF00A0" },
          Delimiter = { fg = "#FF00A0" },
          Type = { fg = "#00A6FF" },
          Structure = { fg = "#00A6FF" },
          StorageClass = { fg = "#00A6FF" },
          PreProc = { fg = "#00C8FF" },
          Include = { fg = "#00C8FF" },
          Special = { fg = "#FF00A0" },
          SpecialChar = { fg = "#FF00A0" },
          Error = { fg = "#FF375F", bold = true },
          ErrorMsg = { fg = "#FF375F", bold = true },
          WarningMsg = { fg = "#FFB800" },

          -- Treesitter
          ["@comment"] = { fg = "#747B95", italic = true },
          ["@string"] = { fg = "#FCEE09" },
          ["@string.escape"] = { fg = "#FF00A0" },
          ["@number"] = { fg = "#FFB800" },
          ["@boolean"] = { fg = "#FFB800" },
          ["@constant"] = { fg = "#8F00FF" },
          ["@constant.builtin"] = { fg = "#8F00FF" },
          ["@variable"] = { fg = "#00D9FF" },
          ["@variable.parameter"] = { fg = "#E6E9EF" },
          ["@variable.member"] = { fg = "#9AA4B2" },
          ["@property"] = { fg = "#9AA4B2" },
          ["@function"] = { fg = "#00FF9F" },
          ["@function.builtin"] = { fg = "#00FF9F" },
          ["@function.call"] = { fg = "#00FF9F" },
          ["@method"] = { fg = "#00FF9F" },
          ["@keyword"] = { fg = "#8F00FF", bold = true },
          ["@keyword.function"] = { fg = "#8F00FF", bold = true },
          ["@keyword.return"] = { fg = "#8F00FF", bold = true },
          ["@keyword.import"] = { fg = "#00C8FF" },
          ["@operator"] = { fg = "#FF00A0" },
          ["@punctuation.delimiter"] = { fg = "#FF00A0" },
          ["@punctuation.bracket"] = { fg = "#FF00A0" },
          ["@type"] = { fg = "#00A6FF" },
          ["@type.builtin"] = { fg = "#00A6FF" },

          -- Diagnostics
          DiagnosticError = { fg = "#FF375F" },
          DiagnosticWarn = { fg = "#FFB800" },
          DiagnosticInfo = { fg = "#00D9FF" },
          DiagnosticHint = { fg = "#328B69" },
          DiagnosticOk = { fg = "#00FF41" },

          -- NvimTree & Snacks
          NvimTreeFolderName = { fg = "#00D9FF" },
          NvimTreeOpenedFolderName = { fg = "#00F0FF", bold = true },
          NvimTreeEmptyFolderName = { fg = "#747B95" },
          NvimTreeFolderIcon = { fg = "#00C8FF" },
          NvimTreeExecFile = { fg = "#00FF9F" },
          NvimTreeGitDirty = { fg = "#FFB800" },
          NvimTreeGitNew = { fg = "#00FF41" },
          NvimTreeGitDeleted = { fg = "#FF375F" },
          SnacksPickerBorder = { fg = "#00C8FF" },
          SnacksPickerMatch = { fg = "#00F0FF", bold = true },
        }

        for group, opts in pairs(highlights) do
          vim.api.nvim_set_hl(0, group, opts)
        end
      end

      local function set_markdown_highlights()
        local headings = {
          { fg = "#00F0FF", bg = "#0E2433" }, -- H1 (cyberpunk bright cyan)
          { fg = "#00FF9F", bg = "#0D2B22" }, -- H2 (cyberpunk neon green)
          { fg = "#8F00FF", bg = "#1F1233" }, -- H3 (cyberpunk electric violet)
          { fg = "#FCEE09", bg = "#2B280D" }, -- H4 (cyberpunk yellow)
          { fg = "#FF00A0", bg = "#2E0D22" }, -- H5 (cyberpunk neon magenta)
          { fg = "#00A6FF", bg = "#0D2033" }, -- H6 (cyberpunk bright blue)
        }
        for i, h in ipairs(headings) do
          vim.api.nvim_set_hl(0, "Headline" .. i .. "Bg", { fg = h.fg, bg = h.bg, bold = true })
          vim.api.nvim_set_hl(0, "Headline" .. i .. "Fg", { fg = h.fg, bold = true })
          vim.api.nvim_set_hl(0, "@markup.heading." .. i .. ".markdown", { fg = h.fg, bg = h.bg, bold = true })
        end
        vim.api.nvim_set_hl(0, "FoldColumn", { fg = "#00C8FF", bg = "none" })
      end

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("TransparentBackground", { clear = true }),
        callback = function()
          set_cyberpunk_highlights()
          set_transparent_bg()
          set_markdown_highlights()
        end,
      })

      vim.opt.background = "dark"
      vim.cmd.colorscheme("oxocarbon")
      set_cyberpunk_highlights()
      set_transparent_bg()
      set_markdown_highlights()
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    enabled = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      ignore = function(buf)
        return vim.api.nvim_buf_get_name(buf):match("fffile preview$") ~= nil
      end,
      bullet = {
        enabled = true,
      },
      checkbox = {
        enabled = true,
        unchecked = {
          icon = "   󰄱 ",
          highlight = "RenderMarkdownUnchecked",
          scope_highlight = nil,
        },
        checked = {
          icon = "   󰱒 ",
          highlight = "RenderMarkdownChecked",
          scope_highlight = nil,
        },
      },
      html = {
        enabled = true,
        comment = {
          conceal = false,
        },
      },
      link = {
        image = vim.g.neovim_mode == "skitty" and "" or "󰥶 ",
        custom = {
          youtu = { pattern = "youtu%.be", icon = "󰗃 " },
        },
      },
      heading = {
        sign = false,
        icons = { "󰎤 ", "󰎧 ", "󰎪 ", "󰎭 ", "󰎱 ", "󰎳 " },
        backgrounds = {
          "Headline1Bg",
          "Headline2Bg",
          "Headline3Bg",
          "Headline4Bg",
          "Headline5Bg",
          "Headline6Bg",
        },
        foregrounds = {
          "Headline1Fg",
          "Headline2Fg",
          "Headline3Fg",
          "Headline4Fg",
          "Headline5Fg",
          "Headline6Fg",
        },
      },
      code = {
        style = "none",
      },
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local cyberpunk_lualine = {
        normal = {
          a = { fg = "#07090F", bg = "#FF00A0", gui = "bold" },
          b = { fg = "#E6E9EF", bg = "#1B263B" },
          c = { fg = "#9AA4B2", bg = "#07090F" },
        },
        insert = {
          a = { fg = "#07090F", bg = "#00FF9F", gui = "bold" },
        },
        visual = {
          a = { fg = "#07090F", bg = "#FCEE09", gui = "bold" },
        },
        replace = {
          a = { fg = "#07090F", bg = "#FF375F", gui = "bold" },
        },
        command = {
          a = { fg = "#07090F", bg = "#00D9FF", gui = "bold" },
        },
        inactive = {
          a = { fg = "#5C677D", bg = "#07090F" },
          b = { fg = "#5C677D", bg = "#07090F" },
          c = { fg = "#5C677D", bg = "#07090F" },
        },
      }
      require("lualine").setup({
        options = {
          theme = cyberpunk_lualine,
        },
      })
    end,
  },
  {
    "Isrothy/neominimap.nvim",
    enabled = false,
    version = "v3.x.x",
    lazy = false,
    init = function()
      vim.g.neominimap = {
        auto_enable = true,
        layout = "split",
        split = {
          direction = "right",
          minimap_width = 15,
          fix_width = true,
          close_if_last_window = true,
        },
      }
    end,
  },
}, {
  rocks = { enabled = false },
})

local md_fold_cache = {}

function _G.markdown_foldexpr(lnum)
  local buf = vim.api.nvim_get_current_buf()
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local cache = md_fold_cache[buf]
  if not cache or cache.tick ~= tick then
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local levels = {}
    local fence = nil
    for i, line in ipairs(lines) do
      local f = line:match("^%s*(```+)") or line:match("^%s*(~~~+)")
      if f then
        if not fence then
          fence = f:sub(1, 1)
        elseif f:sub(1, 1) == fence then
          fence = nil
        end
        levels[i] = "="
      elseif fence then
        levels[i] = "="
      else
        local hashes = line:match("^(#+)%s")
        if hashes and #hashes <= 6 then
          levels[i] = ">" .. #hashes
        else
          levels[i] = "="
        end
      end
    end
    cache = { tick = tick, levels = levels }
    md_fold_cache[buf] = cache
  end
  return cache.levels[lnum] or "="
end

local function refresh_markdown_folds(win)
  win = win or vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if vim.bo[buf].filetype ~= "markdown" then
    return
  end
  vim.api.nvim_win_call(win, function()
    if vim.wo.foldmethod ~= "expr" then
      return
    end
    local closed = {}
    local line_count = vim.api.nvim_buf_line_count(buf)
    local l = 1
    while l <= line_count do
      local end_l = vim.fn.foldclosedend(l)
      if end_l ~= -1 then
        closed[#closed + 1] = l
        l = end_l + 1
      else
        l = l + 1
      end
    end
    local view = vim.fn.winsaveview()
    vim.wo.foldexpr = "v:lua.markdown_foldexpr(v:lnum)"
    for _, cl in ipairs(closed) do
      if cl <= line_count and vim.fn.foldlevel(cl) > 0 then
        pcall(vim.cmd, cl .. "foldclose")
      end
    end
    vim.fn.winrestview(view)
  end)
end

function _G.markdown_toggle_fold()
  local line = vim.fn.getmousepos().line
  if line > 0 and vim.fn.foldlevel(line) > 0 then
    vim.cmd(line .. (vim.fn.foldclosed(line) == -1 and "foldclose" or "foldopen"))
  end
end

function _G.markdown_statuscolumn()
  local lnum = vim.v.lnum
  local fold_icon = "  "
  if vim.v.virtnum == 0 and vim.fn.foldlevel(lnum) > 0 then
    if vim.fn.foldclosed(lnum) == lnum then
      fold_icon = "%@v:lua.markdown_toggle_fold@%#FoldColumn# %*%T"
    elseif tostring(_G.markdown_foldexpr(lnum)):sub(1, 1) == ">" then
      fold_icon = "%@v:lua.markdown_toggle_fold@%#FoldColumn# %*%T"
    end
  end
  local num = vim.v.virtnum == 0 and tostring(lnum) or ""
  return "%s" .. fold_icon .. "%=" .. num .. " "
end

vim.api.nvim_create_autocmd("BufUnload", {
  group = vim.api.nvim_create_augroup("MarkdownFoldCacheCleanup", { clear = true }),
  callback = function(args)
    md_fold_cache[args.buf] = nil
  end,
})

local md_fold_group = vim.api.nvim_create_augroup("MarkdownFolding", { clear = true })

vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  group = md_fold_group,
  callback = function(args)
    if vim.bo[args.buf].filetype ~= "markdown" then
      return
    end
    local first_setup = vim.wo.foldmethod ~= "expr" or vim.wo.foldexpr ~= "v:lua.markdown_foldexpr(v:lnum)"
    vim.opt_local.foldmethod = "expr"
    vim.opt_local.foldexpr = "v:lua.markdown_foldexpr(v:lnum)"
    vim.opt_local.foldenable = true
    if first_setup then
      vim.opt_local.foldlevel = 99
    end
    vim.opt_local.foldcolumn = "0"
    vim.opt_local.statuscolumn = "%!v:lua.markdown_statuscolumn()"
    vim.opt_local.foldtext = ""
    vim.opt_local.fillchars:append({
      fold = " ",
    })

    vim.keymap.set("n", "<Tab>", function()
      if vim.fn.foldlevel(".") > 0 then
        vim.cmd("normal! za")
      end
    end, { buffer = args.buf, silent = true, desc = "Toggle markdown heading fold" })

    vim.keymap.set("n", "<S-Tab>", function()
      local has_closed = false
      for l = 1, vim.api.nvim_buf_line_count(args.buf) do
        if vim.fn.foldclosed(l) ~= -1 then
          has_closed = true
          break
        end
      end
      vim.cmd(has_closed and "normal! zR" or "normal! zM")
    end, { buffer = args.buf, silent = true, desc = "Toggle all markdown folds" })
  end,
})

vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "BufReadPost", "BufWritePost" }, {
  group = md_fold_group,
  callback = function(args)
    if vim.bo[args.buf].filetype ~= "markdown" then
      return
    end
    refresh_markdown_folds()
  end,
})

local aux_filetypes = {
  NvimTree = true,
  neominimap = true,
}

local function is_aux_win(winid)
  if not vim.api.nvim_win_is_valid(winid) then
    return true
  end
  if vim.api.nvim_win_get_config(winid).relative ~= "" then
    return true
  end
  local buf = vim.api.nvim_win_get_buf(winid)
  return aux_filetypes[vim.bo[buf].filetype] == true
end

local function get_real_wins(tabpage)
  local real_wins = {}
  for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(tabpage)) do
    if not is_aux_win(winid) then
      real_wins[#real_wins + 1] = winid
    end
  end
  return real_wins
end

local aux_close_group = vim.api.nvim_create_augroup("AutoCloseAuxWindows", { clear = true })

vim.api.nvim_create_autocmd("QuitPre", {
  group = aux_close_group,
  callback = function()
    local cur_win = vim.api.nvim_get_current_win()
    if is_aux_win(cur_win) then
      return
    end
    local cur_buf = vim.api.nvim_win_get_buf(cur_win)
    if vim.bo[cur_buf].modified then
      return
    end
    local tabpage = vim.api.nvim_get_current_tabpage()
    local real_wins = get_real_wins(tabpage)
    if #real_wins == 1 and real_wins[1] == cur_win then
      for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(tabpage)) do
        if winid ~= cur_win and is_aux_win(winid) and vim.api.nvim_win_get_config(winid).relative == "" then
          pcall(vim.api.nvim_win_close, winid, true)
        end
      end
    end
  end,
})

vim.api.nvim_create_autocmd("WinEnter", {
  group = aux_close_group,
  callback = function()
    if #vim.api.nvim_list_tabpages() ~= 1 then
      return
    end
    local cur_win = vim.api.nvim_get_current_win()
    if not is_aux_win(cur_win) or #get_real_wins(0) > 0 then
      return
    end
    vim.schedule(function()
      if #vim.api.nvim_list_tabpages() == 1 and #get_real_wins(0) == 0 then
        local has_modified = false
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].modified then
            has_modified = true
            break
          end
        end
        if has_modified then
          pcall(vim.cmd, "confirm qa")
        else
          pcall(vim.cmd, "qa")
        end
      end
    end)
  end,
})
