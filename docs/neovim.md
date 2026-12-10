# Neovim の使い方

`nvim/init.lua` で入れているプラグインと、自分で割り当てたキーのメモです。

## キーの読み方

| 書き方 | 押し方 |
|---|---|
| <kbd>⌃ Ctrl</kbd> + <kbd>J</kbd> | 同時に押す(Ctrl を押したまま J) |
| <kbd>,</kbd> → <kbd>f</kbd> | 順に押す(カンマを押して離してから f) |
| <kbd>⇧ Shift</kbd> + <kbd>K</kbd> | 大文字の K。英字は、Shift と書いていなければ小文字 |
| <kbd>⌃ Ctrl</kbd> + <kbd>U</kbd> → <kbd>⌃ Ctrl</kbd> + <kbd>F</kbd> | Ctrl を押したまま U、続けて F |
| <kbd>\\</kbd> | Leader キー(既定のバックスラッシュ) |

ノーマルモード(挿入モードでないとき)で押します。

## 🔍 探して開く(fzf-lua)

どれも画面の真ん中に一覧が出ます。左が一覧、右がプレビュー、下の行が入力欄です。文字を打つと一覧があいまい検索で絞られ、<kbd>Enter</kbd> で開きます。

```
╭───────────────────────────────────────────────────────╮
│ app/models/user.rb        │ class User < Application… │
│ app/models/company.rb     │   has_many :posts         │
│ > config/routes.rb        │   ...                     │
│                           │    (右はプレビュー)        │
│ > user█  (入力欄)          │                           │
╰───────────────────────────────────────────────────────╯
```

### 📄 最近のファイル

<kbd>,</kbd> → <kbd>f</kbd> または <kbd>⌃ Ctrl</kbd> + <kbd>U</kbd> → <kbd>⌃ Ctrl</kbd> + <kbd>R</kbd>

- 最近開いたファイルが、新しい順に並ぶ(500 件まで)。今開いているセッションで開いたものも入る
- ディレクトリに関係なく、どのプロジェクトのファイルも出る
- 使いどころ:さっき見ていたファイルに戻りたいとき

### 🗂 ファイル一覧

<kbd>⌃ Ctrl</kbd> + <kbd>U</kbd> → <kbd>⌃ Ctrl</kbd> + <kbd>F</kbd>

- 今のディレクトリより下の、すべてのファイルが並ぶ(fd で探す)
- 隠しファイル(`.github` など)も出る。`.git` の中と `.gitignore` にあるものは出ない
- 使いどころ:名前の一部だけ覚えているファイルを開くとき(`usrb` → `app/models/user.rb`)

### 🔎 grep(ファイルの中身を探す)

<kbd>,</kbd> → <kbd>g</kbd>

1. 画面の下に `Grep>` と出るので、探す文字を打って <kbd>Enter</kbd>
2. 今のディレクトリより下を rg で探し、当たった行が `ファイル:行:列: 中身` で並ぶ
3. 一覧の入力欄に打つと、結果をさらに絞れる
4. <kbd>Enter</kbd> で、その行に飛ぶ

- 探す文字は正規表現(`def \w+_path` など)
- 小文字だけなら大文字小文字を区別しない。大文字を入れると区別する(スマートケース)
- `.gitignore` にあるファイルと隠しファイルは探さない
- 一覧で <kbd>⌃ Ctrl</kbd> + <kbd>G</kbd> を押すと、打つたびに探し直す方式(live grep)に切り替わる

### 🎯 カーソルの単語で grep

<kbd>,</kbd> → <kbd>c</kbd> → <kbd>g</kbd>

- <kbd>,</kbd> → <kbd>g</kbd> と同じだが、`Grep>` にカーソルの下の単語が入った状態で始まる
- そのまま <kbd>Enter</kbd> で探す。直してから探すこともできる
- 使いどころ:メソッド名にカーソルを置いて、使っているところを探すとき

### ↩️ grep の結果を開き直す

<kbd>,</kbd> → <kbd>r</kbd>

- 最後の grep を、同じ検索語・同じ絞り込みのまま開き直す
- 使いどころ:grep の結果から 1 つ開いて見たあと、次の候補を見に戻るとき

### 🦘 定義へ飛ぶ・戻る

| キー | すること |
|---|---|
| <kbd>,</kbd> → <kbd>j</kbd>(**j**ump) | カーソルの下のクラスやメソッドの定義へ飛ぶ。ファイルをまたいで飛ぶ(VS Code の Cmd+クリック) |
| <kbd>,</kbd> → <kbd>b</kbd>(**b**ack) | 飛ぶ前の場所に戻る |

- 例:`class CareersController < ApplicationController` の `ApplicationController` の上で <kbd>,</kbd> → <kbd>j</kbd> → `application_controller.rb` が開く。<kbd>,</kbd> → <kbd>b</kbd> で元の行に戻る
- 飛んだ先でさらに <kbd>,</kbd> → <kbd>j</kbd> で奥へ進み、<kbd>,</kbd> → <kbd>b</kbd> で 1 つずつ戻れる
- 下の一覧から飛んだときも、<kbd>,</kbd> → <kbd>b</kbd> で戻れる
- LSP がつながっていないファイルでは、ctags の目次(`tags` ファイル)で探す。目次もなければ「タグファイルがない」と出る

### 📖 コードを読む(LSP の一覧)

LSP がつながっているファイルで使います。どれも一覧がプレビュー付きで出て、<kbd>Enter</kbd> でその場所に飛びます。戻るときは <kbd>,</kbd> → <kbd>b</kbd>。

| キー | 出る一覧 | 使いどころ |
|---|---|---|
| <kbd>,</kbd> → <kbd>o</kbd> | このファイルの目次(クラス・メソッド・定数) | 初めて開いたファイルの全体をつかむ。打って絞れば、メソッドへすぐ飛べる |
| <kbd>,</kbd> → <kbd>s</kbd> | プロジェクト全体のクラス・メソッド | 名前は知っているが、どのファイルにあるか分からないとき。打つたびに探し直す |
| <kbd>,</kbd> → <kbd>u</kbd> | カーソルの下のものを使っているところ | このメソッドを変えたら、どこに影響するか |
| <kbd>,</kbd> → <kbd>i</kbd> | カーソルの下のメソッドを呼んでいるところ(呼び出し元) | 処理の流れを上にたどる |
| <kbd>,</kbd> → <kbd>⇧ Shift</kbd> + <kbd>I</kbd> | カーソルの下のメソッドが呼んでいるところ(呼び出し先) | 処理の流れを下にたどる |

Ruby(ruby-lsp)は呼び出し元・呼び出し先(<kbd>,</kbd> → <kbd>i</kbd> / <kbd>⇧ Shift</kbd> + <kbd>I</kbd>)に対応していません。代わりに <kbd>,</kbd> → <kbd>u</kbd> を使います。TypeScript(tsc)は全部使えます。

### ⌨️ 一覧の中のキー

| キー | すること |
|---|---|
| <kbd>⌃ Ctrl</kbd> + <kbd>J</kbd> / <kbd>⌃ Ctrl</kbd> + <kbd>K</kbd> | 1 つ下 / 上に移る(<kbd>⌃ Ctrl</kbd> + <kbd>N</kbd> / <kbd>P</kbd> でも同じ) |
| <kbd>⌃ Ctrl</kbd> + <kbd>F</kbd> / <kbd>⌃ Ctrl</kbd> + <kbd>B</kbd> | 半ページ下 / 上 |
| <kbd>Enter</kbd> | 今のウィンドウで開く |
| <kbd>⌃ Ctrl</kbd> + <kbd>S</kbd> / <kbd>⌃ Ctrl</kbd> + <kbd>V</kbd> / <kbd>⌃ Ctrl</kbd> + <kbd>T</kbd> | 上下に分割して開く / 左右に分割して開く / 新しいタブで開く |
| <kbd>Tab</kbd> | 選ぶ(いくつか選んで <kbd>Enter</kbd> でまとめて開く) |
| <kbd>⌃ Ctrl</kbd> + <kbd>U</kbd> | 入力欄を消す |
| <kbd>Esc</kbd> | 閉じる |

入力欄から抜けて <kbd>j</kbd> <kbd>k</kbd> で動く使い方(unite のノーマルモード)はできません。

## 🌲 ファイルツリー(netrw)

<kbd>⌃ Ctrl</kbd> + <kbd>T</kbd>

- 左に今のディレクトリの一覧が出る(幅 25%)。もう一度押すと閉じる
- Neovim に最初から入っているファイラ(netrw)を使っている

| キー(一覧の中で) | すること |
|---|---|
| <kbd>Enter</kbd> | ディレクトリを開く / ファイルを右のウィンドウで開く |
| <kbd>-</kbd> | 1 つ上のディレクトリへ |
| <kbd>%</kbd> | ファイルを作る |
| <kbd>⇧ Shift</kbd> + <kbd>D</kbd> → (確認) | 消す |
| <kbd>⇧ Shift</kbd> + <kbd>R</kbd> | 名前を変える |
| <kbd>d</kbd> | ディレクトリを作る |
| <kbd>g</kbd> → <kbd>h</kbd> | 隠しファイルを出す / 隠す |
| <kbd>i</kbd> | 表示を切り替える(一覧 → 詳細 → 横並び → 木) |

## 🪟 ウィンドウの移動

| キー | すること |
|---|---|
| <kbd>⌃ Ctrl</kbd> + <kbd>H</kbd> | 左のウィンドウへ |
| <kbd>⌃ Ctrl</kbd> + <kbd>J</kbd> | 下のウィンドウへ |
| <kbd>⌃ Ctrl</kbd> + <kbd>K</kbd> | 上のウィンドウへ |
| <kbd>⌃ Ctrl</kbd> + <kbd>L</kbd> | 右のウィンドウへ |
| <kbd>\\</kbd> → <kbd>Tab</kbd> | 次のウィンドウへ(順に回る) |

## 🩺 LSP(エラーの表示とコードの移動)

Ruby・TypeScript などのファイルを開くと、LSP のサーバーが見つかればつながります。エラーと警告は行の右に出ます。どの言語で何が要るかは [README の「Neovim の LSP」](../README.md#neovim-の-lsp) にあります。

キーは Neovim の標準のものです(自分では割り当てていない)。

| キー | すること |
|---|---|
| <kbd>⇧ Shift</kbd> + <kbd>K</kbd> | カーソルの下のものの説明(型やドキュメント)を出す |
| <kbd>⌃ Ctrl</kbd> + <kbd>]</kbd> | 定義に飛ぶ(<kbd>,</kbd> → <kbd>j</kbd> と同じ)。戻るのは <kbd>⌃ Ctrl</kbd> + <kbd>O</kbd>(<kbd>,</kbd> → <kbd>b</kbd> と同じ)。Vim の標準の <kbd>⌃ Ctrl</kbd> + <kbd>T</kbd> は netrw に割り当てたので使えない |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>r</kbd> | 使っているところの一覧 |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>n</kbd> | 名前を変える(使っているところもまとめて) |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>a</kbd> | 直し方の候補(コードアクション) |
| <kbd>]</kbd> → <kbd>d</kbd> / <kbd>[</kbd> → <kbd>d</kbd> | 次 / 前のエラー・警告へ |
| <kbd>⌃ Ctrl</kbd> + <kbd>W</kbd> → <kbd>d</kbd> | カーソルの行のエラー・警告を全文で出す |

## 🧩 入れているプラグイン

| プラグイン | 何をするか | 前に使っていたもの |
|---|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | プラグインを入れる・更新する(`:Lazy`) | vim-plug |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | ファイル・最近のファイル・grep の一覧 | unite.vim、neomru.vim、vimproc |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP のサーバーごとの設定 | syntastic |
| (標準)netrw | ファイルツリー | nerdtree |

プラグインのバージョンは固定していません(`lazy-lock.json` は dotfiles で管理しない)。新しい Mac では、`install.sh` を実行したときの最新が入ります。今の Mac で更新するときは `:Lazy update` を実行します。最新で動かなくなったら、古いバージョンに戻すのではなく、PR で dotfiles の設定を最新に合わせて直します。

ステータスライン(vim-airline の代わり)は、Neovim の標準のものを使っています。ファイル名・変更済みの印・LSP の進み具合・エラーと警告の数・行と列が出ます。ブランチ名は出ません。
