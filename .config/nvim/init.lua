-- ============================================================================
-- 1. OPTIONS & SETTINGS
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.signcolumn = "yes"

vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.scrolloff = 8
vim.o.sidescrolloff = 8
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.undofile = true
vim.o.updatetime = 300
vim.o.wrap = false
vim.opt.diffopt:append("linematch:60")
vim.opt.fillchars = { eob = " " }
vim.opt.iskeyword:append("-")

vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99

-- VimTeX setting
vim.g.vimtex_view_method = "general"

-- ============================================================================
-- 2. PLUGIN MANAGER (Neovim 0.11+)
-- ============================================================================
vim.pack.add {
    'https://github.com/folke/tokyonight.nvim',
    'https://github.com/nvim-mini/mini.nvim',
    'https://github.com/ibhagwan/fzf-lua',
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/folke/which-key.nvim',
    'https://github.com/folke/flash.nvim',
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/lervag/vimtex',
    'https://github.com/stevearc/conform.nvim',
    { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('*') },
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/epwalsh/obsidian.nvim',
    'https://github.com/lazyverilog/LazyVerilog',
    'https://github.com/rafamadriz/friendly-snippets',
}

-- ============================================================================
-- 3. COLORSCHEME
-- ============================================================================
vim.cmd.colorscheme("tokyonight-storm")

-- ============================================================================
-- 4. WHICH-KEY SETUP
-- ============================================================================
local wk = require("which-key")
wk.setup()
wk.add({
    { "<leader>b", group = "Buffers" },
    { "<leader>c", group = "Code / Diagnostics" },
    { "<leader>f", group = "Find / FZF" },
    { "<leader>g", group = "Git" },
    { "<leader>l", group = "LaTeX / VimTeX" },
    { "<leader>o", group = "Obsidian / Notes" },
    { "<leader>q", group = "Quickfix" },
    { "<leader>s", group = "Splits / Search" },
    { "<leader>t", group = "Toggle" },
    { "<leader>v", group = "Verilog / LazyVerilog" },
})

-- ============================================================================
-- 5. TREESITTER SETUP
-- ============================================================================
-- Neovim 0.12 starts Treesitter highlighting automatically for installed parsers.
-- Enable Treesitter indentation where available.
vim.api.nvim_create_autocmd("FileType", {
    callback = function()
        pcall(function()
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end)
    end,
})

-- ============================================================================
-- 6. COMPLETION (blink.cmp)
-- ============================================================================
require("blink.cmp").setup({
    keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    },
    appearance = {
        nerd_font_variant = "mono",
    },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },
    snippets = {
        preset = "default", -- Uses Neovim 0.10+ native vim.snippet
    },
})

-- ============================================================================
-- 7. FORMATTING (conform.nvim)
-- ============================================================================
require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
        rust = { "rustfmt" },
    },
    format_on_save = {
        timeout_ms = 2000,
        lsp_format = "fallback",
    },
})

-- ============================================================================
-- 8. LAZYVERILOG PLUGIN SETUP
-- ============================================================================
require("lazyverilog").setup({
    inlay_hints = true,
    folding = true,
    capabilities = require("blink.cmp").get_lsp_capabilities(),
})

-- LazyVerilog Keymaps
vim.keymap.set("n", "<leader>vt", "<cmd>RtlTree<CR>", { desc = "RTL hierarchy tree" })
vim.keymap.set("n", "<leader>vT", "<cmd>RtlTreeReverse<CR>", { desc = "Reverse RTL hierarchy tree" })
vim.keymap.set("n", "<leader>vl", "<cmd>Lint<CR>", { desc = "Lint current buffer" })
vim.keymap.set("n", "<leader>vL", "<cmd>LintAll<CR>", { desc = "Lint workspace files" })

-- ============================================================================
-- 9. LSP CONFIGURATION & AUTOCMDS
-- ============================================================================
-- LazyVerilog LSP definition
vim.lsp.config("lazyverilog", {
    cmd = { "lazyverilog-lsp" },
    filetypes = { "verilog", "systemverilog" },
    root_markers = { "lazyverilog.toml", ".git" },
})

-- Astral's ty Language Server for Python
vim.lsp.config("ty", {
    cmd = { "ty", "server" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
})

vim.lsp.config("*", {
    capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.enable({
    "ty",
    "clangd",
    "rust_analyzer",
    "texlab",
    "lazyverilog",
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local opts = { buffer = ev.buf, silent = true }
        local fzf = require("fzf-lua")

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
        end

        vim.keymap.set("n", "gd", fzf.lsp_definitions, opts)
        vim.keymap.set("n", "gr", fzf.lsp_references, opts)
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set({ "n", "v" }, "<leader>ca", fzf.lsp_code_actions, opts)
    end,
})

-- ============================================================================
-- 10. DIAGNOSTICS & UI
-- ============================================================================
local diagnostic_signs = {
    Error = "\u{f057} ",
    Warn  = "\u{f071} ",
    Hint  = "\u{ea61} ",
    Info  = "\u{f05a} ",
}

vim.diagnostic.config({
    virtual_text = { prefix = "●", spacing = 4 },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = diagnostic_signs.Error,
            [vim.diagnostic.severity.WARN]  = diagnostic_signs.Warn,
            [vim.diagnostic.severity.INFO]  = diagnostic_signs.Info,
            [vim.diagnostic.severity.HINT]  = diagnostic_signs.Hint,
        },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = {
        border = "rounded",
        source = true,
    },
})

do
    local orig = vim.lsp.util.open_floating_preview
    function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
        opts = opts or {}
        opts.border = opts.border or "rounded"
        return orig(contents, syntax, opts, ...)
    end
end

-- ============================================================================
-- 11. MINI.NVIM MODULES
-- ============================================================================
require("mini.ai").setup()
require("mini.surround").setup()
require("mini.icons").setup()
require("mini.statusline").setup()
require("mini.pairs").setup()
require("mini.indentscope").setup()
require("mini.trailspace").setup()
require("mini.bufremove").setup()
require("mini.diff").setup({
    source = require("mini.diff").gen_source.git(),
})

-- ============================================================================
-- 12. YAZI FILE MANAGER (Native Floating Window, No Plugin)
-- ============================================================================
local function open_yazi(dir_only)
    local target = dir_only and vim.fn.getcwd() or vim.api.nvim_buf_get_name(0)
    if target == "" or vim.bo.buftype ~= "" then
        target = vim.fn.getcwd()
    end

    local tmp = vim.fn.tempname()
    local width = math.floor(vim.o.columns * 0.85)
    local height = math.floor(vim.o.lines * 0.85)
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) / 2)

    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
    })

    vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = buf, nowait = true })

    local cmd = string.format("yazi %s --chooser-file=%s", vim.fn.fnameescape(target), vim.fn.fnameescape(tmp))

    vim.fn.termopen(cmd, {
        on_exit = function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
            if vim.api.nvim_buf_is_valid(buf) then
                vim.api.nvim_buf_delete(buf, { force = true })
            end

            if vim.fn.filereadable(tmp) == 1 then
                local lines = vim.fn.readfile(tmp)
                for _, file in ipairs(lines) do
                    if file ~= "" then
                        vim.cmd.edit(vim.fn.fnameescape(file))
                    end
                end
                vim.fn.delete(tmp)
            end
        end,
    })

    vim.cmd("startinsert")
end

vim.keymap.set("n", "<leader>e", function() open_yazi(false) end, { desc = "File explorer (Yazi)" })
vim.keymap.set("n", "<leader>E", function() open_yazi(true) end, { desc = "File explorer in cwd (Yazi)" })

-- ============================================================================
-- 13. TERMINAL TOGGLE
-- ============================================================================
local term_buf, term_win
local function toggle_terminal()
    if term_win and vim.api.nvim_win_is_valid(term_win) then
        vim.api.nvim_win_hide(term_win)
        term_win = nil
    else
        vim.cmd("botright 15split")
        if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
            vim.api.nvim_win_set_buf(0, term_buf)
        else
            vim.cmd("terminal")
            term_buf = vim.api.nvim_get_current_buf()
        end
        term_win = vim.api.nvim_get_current_win()
        vim.cmd("startinsert")
    end
end

vim.keymap.set({ "n", "t" }, "<leader>tt", toggle_terminal, { desc = "Toggle terminal" })

-- ============================================================================
-- 14. FZF-LUA KEYMAPS
-- ============================================================================
local fzf = require("fzf-lua")

vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fo", fzf.oldfiles, { desc = "Recent files" })
vim.keymap.set("n", "<leader>fh", fzf.help_tags, { desc = "Help tags" })
vim.keymap.set("n", "<leader>fr", fzf.resume, { desc = "Resume last search" })
vim.keymap.set("n", "<leader>fx", fzf.diagnostics_document, { desc = "Document diagnostics" })
vim.keymap.set("n", "<leader>fX", fzf.diagnostics_workspace, { desc = "Workspace diagnostics" })
vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>fS", fzf.lsp_live_workspace_symbols, { desc = "Workspace symbols" })
vim.keymap.set("n", "<leader>fw", function() fzf.grep({ search = vim.fn.expand("<cword>") }) end, { desc = "Find word under cursor" })
vim.keymap.set("n", "<leader>gf", fzf.git_files, { desc = "Git files" })
vim.keymap.set("n", "<leader>gs", fzf.git_status, { desc = "Git status" })
vim.keymap.set("n", "<leader>gc", fzf.git_commits, { desc = "Git commits" })
vim.keymap.set("n", "<leader>gb", fzf.git_branches, { desc = "Git branches" })

-- ============================================================================
-- 15. FLASH
-- ============================================================================
require("flash").setup()
vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash jump" })
vim.keymap.set({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash treesitter" })

-- ============================================================================
-- 16. GENERAL KEYMAPS
-- ============================================================================

-- Save & Quit
vim.keymap.set("n", "<leader>w", "<cmd>w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>qq", "<cmd>q<CR>", { desc = "Quit window" })
vim.keymap.set("n", "<leader>Q", "<cmd>qa!<CR>", { desc = "Force quit all" })

-- Navigation & Centering
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Buffer Navigation
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Prev buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "[b", "<cmd>bprevious<CR>", { desc = "Prev buffer" })
vim.keymap.set("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<CR>", { desc = "Prev buffer" })
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bd", function() require("mini.bufremove").delete(0, false) end, { desc = "Delete buffer" })

-- Indentation
vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Line Joining
vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines without moving cursor" })

-- Search & Replace
vim.keymap.set("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })
vim.keymap.set("v", "<leader>sr", [["hy:%s/<C-r>h//gI<Left><Left><Left>]], { desc = "Replace selection" })

-- Formatting & Inlay Hints
vim.keymap.set({ "n", "v" }, "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end, { desc = "Format buffer / selection" })
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show line diagnostic" })
vim.keymap.set("n", "<leader>th", function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end, { desc = "Toggle inlay hints" })

-- Quickfix Navigation (Centering)
vim.keymap.set("n", "[q", "<cmd>cprev<CR>zz", { desc = "Previous quickfix item" })
vim.keymap.set("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
vim.keymap.set("n", "<leader>qo", "<cmd>copen<CR>", { desc = "Open quickfix list" })
vim.keymap.set("n", "<leader>qc", "<cmd>cclose<CR>", { desc = "Close quickfix list" })

-- Terminal Mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Window Focus
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Focus bottom window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Focus top window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })

-- Splits Management
vim.keymap.set("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Split window vertically" })
vim.keymap.set("n", "<leader>sh", "<cmd>split<CR>", { desc = "Split window horizontally" })
vim.keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
vim.keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })
vim.keymap.set("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase window height" })
vim.keymap.set("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
vim.keymap.set("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })

-- Move Lines
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selected lines down" })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selected lines up" })
vim.keymap.set("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move current line down" })
vim.keymap.set("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move current line up" })

-- System Clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
vim.keymap.set("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
vim.keymap.set("n", "<leader>p", [["+p]], { desc = "Paste from system clipboard" })
vim.keymap.set("n", "<leader>P", [["+P]], { desc = "Paste before from system clipboard" })
vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Paste without losing yanked text" })
vim.keymap.set({ "n", "v" }, "<leader>x", [["_d]], { desc = "Delete without yanking" })

-- ============================================================================
-- 17. AUTOCMDS
-- ============================================================================
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "markdown",
    callback = function()
        vim.opt_local.conceallevel = 2
    end,
})
