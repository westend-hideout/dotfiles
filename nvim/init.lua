-- Neovim の設定。プラグインは lazy.nvim で入れる(初めて起動したときに lazy.nvim 自体を取ってくる)。
-- vim-plug の頃の init.vim から移した。unite → fzf-lua、nerdtree → netrw、syntastic → LSP、
-- vim-airline → 標準のステータスライン。キーの割り当ては docs/neovim.md にまとめている。

-- == Leader キー ===============================================
-- 自分の割り当ては <Space> + 分類 + 機能(例:<Space>ff)。分類は f ファイル、s 探す、c コード、g git。
-- lazy.nvim の keys も Leader を使うので、どの割り当てより先に決める
vim.g.mapleader = " "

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
vim.keymap.set("n", "<Leader><Tab>", "<C-w>w", { desc = "次のウィンドウへ移る" })

-- == 定義へ飛ぶ・戻る ==========================================
-- <Space>j(jump)で定義へ。LSP がつながっていれば LSP で、ファイルをまたいで飛ぶ。
-- <Space>b(back)で jump で飛んだ元の場所へ戻る(ジャンプリストを 1 つ戻るので、一覧から飛んだあとも戻れる)
vim.keymap.set("n", "<Leader>j", "<C-]>", { desc = "jump:カーソルの下の名前の定義へ飛ぶ(back で戻る)" })
vim.keymap.set("n", "<Leader>b", "<C-o>", { desc = "back:jump で飛んだ元の場所に戻る" })

-- == 外で書き換えられたファイルを読み直す ======================
-- Claude Code が書き換えたファイルを、開いたままでも新しい中身にする。
-- autoread は既定で有効だが、確かめるのは :checktime したときだけなので、
-- Neovim に戻ったとき(FocusGained)、バッファに入ったとき、手を止めたとき(CursorHold、4 秒)に確かめる。
-- Neovim 側でも編集中なら、読み直すかどうかを聞かれる
local reload = vim.api.nvim_create_augroup("ReloadChangedFiles", { clear = true })
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  group = reload,
  callback = function()
    -- コマンドライン(q: など)の中では :checktime を使えない
    if vim.fn.getcmdwintype() == "" then vim.cmd.checktime() end
  end,
})
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = reload,
  callback = function(args)
    vim.notify("外で書き換えられたので読み直しました: " .. vim.fn.fnamemodify(args.file, ":."))
  end,
})

-- == ほかのプログラムから話しかける窓口(socket) ================
-- Claude Code などが nvim --server <socket> で、この Neovim にファイルを開かせられるようにする。
-- 場所はプロジェクトごとに決まる:/tmp/nvim-<uid>/<プロジェクトのパスの sha256 の先頭 12 文字>.sock
-- プロジェクトのパスは起動したディレクトリの git rev-parse --show-toplevel、git の外なら pwd -P。
-- 外からは printf %s "$root" | shasum -a 256 | cut -c 1-12 で同じ名前を計算できる。
-- macOS の socket のパスは 104 文字ほどまでなので、パスそのものではなくハッシュにする。
-- つなげば何でも実行させられるので、フォルダは自分だけが使える(700)ものでなければ開かない。
-- 同じプロジェクトで 2 つ目に起動した Neovim は開かない(先に起動したほうが持つ)
local function project_root()
  local git = vim.system({ "git", "rev-parse", "--show-toplevel" }, { text = true }):wait()
  if git.code == 0 then return vim.trim(git.stdout) end
  return vim.uv.fs_realpath(vim.fn.getcwd()) or vim.fn.getcwd()
end

local function start_project_socket()
  local uid = vim.uv.getuid()
  local dir = "/tmp/nvim-" .. uid
  vim.uv.fs_mkdir(dir, tonumber("700", 8))
  -- 先にほかのユーザーが同じ名前で作っていたら使わない
  local stat = vim.uv.fs_lstat(dir)
  if not stat or stat.type ~= "directory" or stat.uid ~= uid or stat.mode % 64 ~= 0 then
    vim.notify(dir .. " が自分だけのフォルダではないので、socket を開きません", vim.log.levels.WARN)
    return
  end
  local path = dir .. "/" .. vim.fn.sha256(project_root()):sub(1, 12) .. ".sock"
  if vim.uv.fs_lstat(path) then
    local ok, chan = pcall(vim.fn.sockconnect, "pipe", path, { rpc = true })
    if ok and chan > 0 then
      vim.fn.chanclose(chan) -- ほかの Neovim が使っている
      return
    end
    os.remove(path) -- 落ちた Neovim が残したもの
  end
  pcall(vim.fn.serverstart, path)
end
start_project_socket()

-- == 変更箇所を順に確かめる(<Space>gj) =======================
-- git diff を Neovim の中で見る。git jump diff(git に付いてくる)で変更箇所を quickfix に入れ、
-- <C-n> / <C-p> で順に飛ぶ。確かめている間だけ gitsigns の印と背景の色を出し、
-- 飛んだ先では変わる前の行を赤で出す。一覧を閉じる(<Space>q)と色も消える
local REVIEW_TITLE = "git の変更箇所  <C-n> 次へ / <C-p> 前へ  <Space>q で閉じる"
local reviewing = false

local function set_reviewing(on)
  reviewing = on
  local gs = require("gitsigns")
  gs.toggle_signs(on)
  gs.toggle_linehl(on)
end

-- 飛んだ先の変更箇所で、変わる前の行(赤)を出す。
-- 開いたばかりのファイルは gitsigns が差分を調べ終わるまで少しかかるので、終わるのを待つ
local function show_old_lines(tries)
  if not reviewing then return end
  tries = tries or 0
  if vim.b.gitsigns_status_dict == nil and tries < 20 then
    vim.defer_fn(function() show_old_lines(tries + 1) end, 50)
    return
  end
  require("gitsigns").preview_hunk_inline()
end

-- 今が一覧の何番目かと、移るキーを画面の下に出す(:messages には残さない)
local function quickfix_hint(edge)
  local qf = vim.fn.getqflist({ idx = 0, size = 0 })
  local text = ("(%d/%d) <C-n> 次へ / <C-p> 前へ"):format(qf.idx, qf.size)
  if edge then text = edge .. "  " .. text end
  vim.api.nvim_echo({ { text } }, false, {})
end

local function git_review()
  local result = vim.system({ "git", "jump", "--stdout", "diff" }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify("git jump diff に失敗しました:\n" .. (result.stderr or ""), vim.log.levels.ERROR)
    return
  end
  local lines = vim.split(result.stdout, "\n", { trimempty = true })
  -- git jump diff に入らない新しいファイル(まだ git add していないもの)は、1 行目を入れる
  local untracked = vim.system({ "git", "ls-files", "--others", "--exclude-standard" }, { text = true }):wait()
  for _, path in ipairs(vim.split(untracked.stdout or "", "\n", { trimempty = true })) do
    table.insert(lines, path .. ":1:1: (新しいファイル)")
  end
  if #lines == 0 then
    vim.notify("変更はありません")
    return
  end
  -- title は一覧の窓の下の行に出るので、キーのヒントも入れておく
  vim.fn.setqflist({}, " ", { title = REVIEW_TITLE, lines = lines, efm = "%f:%l:%c: %m" })
  set_reviewing(true)
  vim.cmd("copen | cfirst")
  quickfix_hint()
  show_old_lines()
end
vim.keymap.set("n", "<Leader>gj", git_review, { desc = "jump:変更箇所を順に確かめる(git diff)" })

-- 確かめている一覧の窓を閉じたら、印と色を消す
vim.api.nvim_create_autocmd("WinClosed", {
  group = vim.api.nvim_create_augroup("GitReview", { clear = true }),
  callback = function(args)
    local win = tonumber(args.match)
    local info = win and vim.fn.getwininfo(win)[1]
    if reviewing and info and info.quickfix == 1 and info.loclist == 0
      and vim.fn.getqflist({ title = 0 }).title == REVIEW_TITLE then
      set_reviewing(false)
    end
  end,
})

-- quickfix の一覧を 1 つずつ移る(]q / [q と同じ)。git の変更箇所のほか、grep の結果を一覧に送ったときにも使える。
-- 元の <C-n> / <C-p>(1 行下 / 上)は j / k と同じなので上書きする
local function quickfix_step(cmd, edge)
  if vim.fn.getqflist({ size = 0 }).size == 0 then
    vim.notify("一覧(quickfix)が空です。<Space>gj で変更箇所を入れられます")
    return
  end
  local ok = pcall(vim.cmd, cmd)
  quickfix_hint(not ok and edge or nil)
  if ok then show_old_lines() end
end
vim.keymap.set("n", "<C-n>", function() quickfix_step("cnext", "最後の箇所です") end, { desc = "一覧の次の箇所へ" })
vim.keymap.set("n", "<C-p>", function() quickfix_step("cprevious", "最初の箇所です") end, { desc = "一覧の前の箇所へ" })
-- どの窓にいても、下の一覧の窓だけを閉じる(:cclose と同じ)
vim.keymap.set("n", "<Leader>q", "<Cmd>cclose<CR>", { desc = "quickfix:下の一覧の窓を閉じる" })

-- == ファイルツリー(Neovim 標準の netrw) ========================
-- nerdtree の代わり。<C-t> で左に開き、もう一度押すと閉じる。
-- 隠しファイルは netrw の既定で表示される
vim.g.netrw_winsize = 25 -- 幅(%)。既定の 50 だと広すぎる
vim.keymap.set("n", "<C-t>", "<Cmd>Lexplore<CR>", { silent = true })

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

-- == 変更箇所の色(gitsigns、<Space>gj で確かめている間だけ出る) ==
-- git diff と同じく、今の行(足した行・変えた行)は緑、変わる前の行は赤。
-- gitsigns の既定は DiffAdd などをそのまま使い、文字が白になってコードの色分けが消える。
-- 背景の色だけにして、コメント(灰色の文字)も読めるよう、普段の背景(#282c34)に近い暗い色にする
local function git_line_highlight()
  local green, red = "#1f3a2a", "#3d2328"
  vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = green })
  vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = green })
  vim.api.nvim_set_hl(0, "GitSignsUntrackedLn", { bg = green }) -- 新しいファイル
  vim.api.nvim_set_hl(0, "GitSignsAddPreview", { bg = green }) -- 変わる前を出しているときの、今の行
  -- 変わる前の行は gitsigns が文字だけで出すので(コードの色分けなし)、文字の色も決める
  vim.api.nvim_set_hl(0, "GitSignsDeleteVirtLn", { bg = red, fg = "#e09ca4" })
  -- 行の中で変わった部分。既定は白黒反転で強すぎるので、少し明るい緑と赤にする
  vim.api.nvim_set_hl(0, "GitSignsAddInline", { bg = "#2f5a3d" })
  vim.api.nvim_set_hl(0, "GitSignsChangeInline", { bg = "#2f5a3d" })
  vim.api.nvim_set_hl(0, "GitSignsDeleteInline", { bg = "#6b2f38" })
  -- stage した行は色を付けない(まだ見ていない行だけに色が残る)。
  -- 空にすると gitsigns が色を入れ直すので、普段の背景(Normal)と同じ色にする
  local normal_bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  for _, kind in ipairs({ "Add", "Change", "Changedelete", "Untracked" }) do
    vim.api.nvim_set_hl(0, "GitSignsStaged" .. kind .. "Ln", { bg = normal_bg })
  end
end
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("GitLineHighlight", { clear = true }),
  callback = git_line_highlight,
})
git_line_highlight()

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
-- default を渡すと、その文字を入れた状態で聞く(<Space>sw のカーソルの単語)。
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
        -- f(find):ファイルを開く
        { "<Leader>ff", function() require("fzf-lua").files() end, desc = "files:ファイルを名前で探して開く" },
        -- 今のセッションで開いたものも含める
        { "<Leader>fr", function() require("fzf-lua").history() end, desc = "recent:最近開いたファイルを開く" },
        -- s(search):中身を探す
        { "<Leader>sg", function() grep_prompt() end, desc = "grep:打った文字で探す" },
        { "<Leader>sw", function() grep_prompt(vim.fn.expand("<cword>")) end, desc = "word:カーソルの単語で探す" },
        { "<Leader>sr", function() require("fzf-lua").grep({ resume = true }) end, desc = "resume:最後の grep の結果を開き直す" },
        -- c(code):LSP の結果をプレビュー付きの一覧で見る(コードを読むとき用)
        { "<Leader>co", function() require("fzf-lua").lsp_document_symbols() end, desc = "outline:このファイルの目次" },
        { "<Leader>cs", function() require("fzf-lua").lsp_live_workspace_symbols() end, desc = "symbol:クラスやメソッドを名前で探す" },
        { "<Leader>cu", function() require("fzf-lua").lsp_references() end, desc = "usages:カーソルの下のものを使っているところ" },
        -- ruby-lsp は対応していない(使っているところ <Space>cu で代わりにする)
        { "<Leader>ci", function() require("fzf-lua").lsp_incoming_calls() end, desc = "incoming:このメソッドを呼んでいるところ(呼び出し元)" },
        { "<Leader>cc", function() require("fzf-lua").lsp_outgoing_calls() end, desc = "callees:このメソッドが呼んでいるところ(呼び出し先)" },
        -- g(git):開いているファイルの履歴を見る(変更箇所を確かめる <Space>gj は上の git_review)
        { "<Leader>gl", function() require("fzf-lua").git_bcommits() end, desc = "log:開いているファイルの変更履歴を見る(git log)" },
        { "<Leader>gb", function() require("fzf-lua").git_blame() end, desc = "blame:各行を最後に変えたコミットを見る(git blame)" },
      },
      opts = {},
    },
    -- 変わった行の印と色、変わる前の行の表示。<Space>gj で確かめている間だけ出す(上の git_review)
    {
      "lewis6991/gitsigns.nvim",
      opts = {
        signcolumn = false, -- 普段は印も色も出さない
        linehl = false,
        attach_to_untracked = true, -- 新しいファイルも、確かめるときは全部の行に色を付ける
      },
    },
    -- LSP のサーバーごとの設定(lsp/*.lua)。有効にするのは下の vim.lsp.enable
    { "neovim/nvim-lspconfig" },
    -- キーの候補を出す。<Space> などを押して待つと、続けて押せるキーと説明(desc)が下に出る
    {
      "nvim-mini/mini.clue",
      config = function()
        local miniclue = require("mini.clue")
        miniclue.setup({
          triggers = {
            { mode = { "n", "x" }, keys = "<Leader>" },
            { mode = "n", keys = "[" },
            { mode = "n", keys = "]" },
            { mode = { "n", "x" }, keys = "g" },
            { mode = "n", keys = "<C-w>" },
            { mode = { "n", "x" }, keys = "z" },
          },
          clues = {
            -- 説明は「頭文字:何をするか」にそろえる(何の頭文字か分かると思い出しやすい)
            { mode = "n", keys = "<Leader>f", desc = "+find:ファイルを開く" },
            { mode = "n", keys = "<Leader>s", desc = "+search:ファイルの中身を探す(grep)" },
            { mode = "n", keys = "<Leader>c", desc = "+code:コードを読む(LSP)" },
            { mode = "n", keys = "<Leader>g", desc = "+git:変更箇所を確かめる・履歴を見る" },
            miniclue.gen_clues.square_brackets(),
            miniclue.gen_clues.g(),
            miniclue.gen_clues.windows(),
            miniclue.gen_clues.z(),
          },
          -- 幅は説明の長さに合わせる(既定は 30 文字分で、説明が切れる)
          window = { delay = 500, config = { width = "auto" } },
        })
      end,
    },
  },
  install = { colorscheme = { "one" } },
  checker = { enabled = false },
})

-- == LSP(syntastic の代わり) ===================================
-- エラーと警告を行の右にも出す(Neovim 0.11 から既定では出ない)
vim.diagnostic.config({ virtual_text = true })

-- サーバーはこの設定では入れない。各 Mac やプロジェクトに入っているものを使い、
-- 見つからないサーバーはつながずに飛ばす(そのまま enable すると、開くたびにエラーが出る)。

-- 開いているファイルから上にたどって、プロジェクトの node_modules/.bin/<bin> を探す
local function project_bin(bufnr, bin)
  for dir in vim.fs.parents(vim.api.nvim_buf_get_name(bufnr)) do
    local path = vim.fs.joinpath(dir, "node_modules/.bin", bin)
    if vim.fn.executable(path) == 1 then return path end
  end
end

local function project_bin_or_path(bufnr, bin)
  return project_bin(bufnr, bin) ~= nil or vim.fn.executable(bin) == 1
end

-- プロジェクトの TypeScript のメジャーバージョン。入っていなければ nil
local function typescript_major(bufnr)
  local tsc = project_bin(bufnr, "tsc")
  if not tsc then return nil end
  local node_modules = vim.fs.dirname(vim.fs.dirname(tsc))
  local ok, pkg = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(vim.fs.joinpath(node_modules, "typescript/package.json")), "\n"))
  end)
  local version = ok and pkg.version and vim.version.parse(pkg.version)
  return version and version.major or nil
end

-- found(bufnr) が真のときだけ、lspconfig の決め方でルートを決めてつなぐ。
-- vim.lsp.config で上書きすると lspconfig の lsp/<name>.lua が読み直され、cmd などが別の関数になる。
-- tsc は root_dir で見つけたパスを cmd で使うので、元の設定をまるごと渡して同じ関数のままにする
local function enable_if(name, found)
  local base = vim.lsp.config[name]
  local root_dir, root_markers = base.root_dir, base.root_markers
  vim.lsp.config(name, vim.tbl_extend("force", base, {
    root_dir = function(bufnr, on_dir)
      if not found(bufnr) then return end
      if type(root_dir) == "function" then return root_dir(bufnr, on_dir) end
      on_dir(root_markers and vim.fs.root(bufnr, root_markers) or vim.fn.getcwd())
    end,
  }))
  vim.lsp.enable(name)
end

-- Ruby / Rails。プロジェクトの Ruby で動かすよう mise x で起動する。
-- ruby-lsp は使う Ruby のバージョンごとに `gem install ruby-lsp` で入れておく。
-- rubocop は、プロジェクトの Gemfile にあれば ruby-lsp が使う
vim.lsp.config("ruby_lsp", {
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start(
      { "mise", "x", "--", "ruby-lsp" },
      dispatchers,
      config and config.root_dir and { cwd = config.cmd_cwd or config.root_dir }
    )
  end,
})
local ruby_lsp_found = {} -- プロジェクトのルートごとに、mise で調べた結果を覚えておく
enable_if("ruby_lsp", function(bufnr)
  local root = vim.fs.root(bufnr, { "Gemfile", ".git" }) or vim.fn.getcwd()
  if ruby_lsp_found[root] == nil then
    ruby_lsp_found[root] = vim.fn.executable("mise") == 1
      and vim.system({ "mise", "which", "ruby-lsp" }, { cwd = root }):wait().code == 0
  end
  return ruby_lsp_found[root]
end)

-- TypeScript / JavaScript。型のチェックはプロジェクトの TypeScript のバージョンで分ける。
-- 7 以上は TypeScript 自身の LSP(tsc --lsp)、7 より前は typescript-language-server
enable_if("tsc", function(bufnr) return (typescript_major(bufnr) or 0) >= 7 end)
enable_if("ts_ls", function(bufnr)
  return (typescript_major(bufnr) or 0) < 7 and project_bin_or_path(bufnr, "typescript-language-server")
end)
-- lint は、プロジェクトに入っているものを使う
enable_if("eslint", function(bufnr)
  return project_bin(bufnr, "eslint") ~= nil and project_bin_or_path(bufnr, "vscode-eslint-language-server")
end)
enable_if("oxlint", function(bufnr) return project_bin_or_path(bufnr, "oxlint") end)

-- Go / Rust / PHP。PATH にあれば使う
enable_if("gopls", function() return vim.fn.executable("gopls") == 1 end)
enable_if("rust_analyzer", function() return vim.fn.executable("rust-analyzer") == 1 end)
enable_if("intelephense", function() return vim.fn.executable("intelephense") == 1 end)
