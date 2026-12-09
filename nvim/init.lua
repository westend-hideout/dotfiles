-- Neovim の設定。プラグインは lazy.nvim で入れる(初めて起動したときに lazy.nvim 自体を取ってくる)。
-- vim-plug の頃の init.vim から順に移している。nerdtree・syntastic・airline の代わりはまだ入れていない。

-- == カラースキーム ============================================
vim.cmd.colorscheme("one")

-- == 基本の設定 ================================================
vim.opt.hlsearch = true
vim.opt.swapfile = false
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.mouse = ""
-- 最近のファイル(oldfiles)を 500 件残す。neomru の 500 件に合わせる
vim.opt.shada = "!,'500,<50,s10,h"

-- == ウィンドウの移動 ==========================================
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<C-l>", "<C-w>l")
vim.keymap.set("n", "<Leader><Tab>", "<C-w>w")

-- == タブ、空白の可視化 ========================================
vim.opt.list = true
vim.opt.listchars = { tab = ">.", trail = "_", extends = ">", precedes = "<", nbsp = "%" }

-- == 全角スペースをハイライト表示 ==============================
local function zenkaku_space_highlight()
  vim.api.nvim_set_hl(0, "ZenkakuSpace", { reverse = true, ctermfg = "DarkMagenta", fg = "DarkMagenta" })
end
local zenkaku = vim.api.nvim_create_augroup("ZenkakuSpace", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", { group = zenkaku, callback = zenkaku_space_highlight })
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter" }, {
  group = zenkaku,
  callback = function() vim.fn.matchadd("ZenkakuSpace", "　") end,
})
zenkaku_space_highlight()

-- == lazy.nvim =================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("lazy.nvim を取得できませんでした:\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

-- unite grep と同じく、検索語を入力欄で聞いて正規表現のまま rg に渡す。
-- default を渡すと、その文字を入れた状態で聞く(,cg のカーソルの単語)。
local function grep_prompt(default)
  local search = vim.fn.input({ prompt = "Grep> ", default = default or "", cancelreturn = "" })
  if search == "" then return end
  require("fzf-lua").grep({ search = search, no_esc = true })
end

require("lazy").setup({
  spec = {
    {
      "ibhagwan/fzf-lua",
      cmd = "FzfLua",
      keys = {
        -- 最近のファイル(今のセッションで開いたものも含める)
        { ",f", function() require("fzf-lua").history() end, desc = "最近のファイル" },
        { "<C-U><C-R>", function() require("fzf-lua").history() end, desc = "最近のファイル" },
        -- ファイル一覧(下の階層まで)
        { "<C-U><C-F>", function() require("fzf-lua").files() end, desc = "ファイル一覧" },
        { ",g", function() grep_prompt() end, desc = "grep" },
        { ",cg", function() grep_prompt(vim.fn.expand("<cword>")) end, desc = "カーソルの単語で grep" },
        { ",r", function() require("fzf-lua").grep({ resume = true }) end, desc = "grep の結果を開き直す" },
      },
      opts = {},
    },
  },
  install = { colorscheme = { "one" } },
  checker = { enabled = false },
})
