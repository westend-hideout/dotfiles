# Neovim の使い方

`nvim/init.lua` で入れているプラグインと、自分で割り当てたキーのメモです。

## キーの読み方

| 書き方 | 押し方 |
|---|---|
| <kbd>⌃ Ctrl</kbd> + <kbd>J</kbd> | 同時に押す(Ctrl を押したまま J) |
| <kbd>␣ Space</kbd> → <kbd>f</kbd> → <kbd>f</kbd> | 順に押す(スペースを押して離してから f、f) |
| <kbd>⇧ Shift</kbd> + <kbd>K</kbd> | 大文字の K。英字は、Shift と書いていなければ小文字 |

ノーマルモード(挿入モードでないとき)で押します。

## 💡 キーを忘れたら

自分で割り当てたキーは、<kbd>␣ Space</kbd>(Leader キー)から始まります。2 文字目が分類、3 文字目が機能です。

| 2 文字目 | 分類 |
|---|---|
| <kbd>f</kbd>(**f**ind) | ファイルを開く |
| <kbd>s</kbd>(**s**earch) | 中身を探す |
| <kbd>c</kbd>(**c**ode) | コードを読む(LSP) |
| <kbd>g</kbd>(**g**it) | 変更箇所を確かめる・履歴を見る |

よく使うもの(<kbd>j</kbd> jump、<kbd>b</kbd> back、<kbd>q</kbd> quickfix を閉じる、<kbd>Tab</kbd> 次のウィンドウ)は、分類なしの 2 打です。

<kbd>␣ Space</kbd> を押して少し待つと、画面の下に続けて押せるキーと説明が出ます(mini.clue)。説明は `頭文字:何をするか` の形にそろえているので、何の頭文字かで思い出せます(例:`files:ファイルを名前で探して開く`)。<kbd>␣ Space</kbd> → <kbd>c</kbd> まで押して待てば、コードを読むキーだけが出ます。<kbd>g</kbd>、<kbd>z</kbd>、<kbd>[</kbd>、<kbd>]</kbd>、<kbd>⌃ Ctrl</kbd> + <kbd>W</kbd> でも、Vim の標準のキーの候補が出ます。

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

<kbd>␣ Space</kbd> → <kbd>f</kbd> → <kbd>r</kbd>(**f**ind **r**ecent)

- 最近開いたファイルが、新しい順に並ぶ(500 件まで)。今開いているセッションで開いたものも入る
- ディレクトリに関係なく、どのプロジェクトのファイルも出る
- 使いどころ:さっき見ていたファイルに戻りたいとき

### 🗂 ファイル一覧

<kbd>␣ Space</kbd> → <kbd>f</kbd> → <kbd>f</kbd>(**f**ind **f**iles)

- 今のディレクトリより下の、すべてのファイルが並ぶ(fd で探す)
- 隠しファイル(`.github` など)も出る。`.git` の中と `.gitignore` にあるものは出ない
- 使いどころ:名前の一部だけ覚えているファイルを開くとき(`usrb` → `app/models/user.rb`)

### 🔎 grep(ファイルの中身を探す)

<kbd>␣ Space</kbd> → <kbd>s</kbd> → <kbd>g</kbd>(**s**earch **g**rep)

1. 画面の下に `Grep>` と出るので、探す文字を打って <kbd>Enter</kbd>
2. 今のディレクトリより下を rg で探し、当たった行が `ファイル:行:列: 中身` で並ぶ
3. 一覧の入力欄に打つと、結果をさらに絞れる
4. <kbd>Enter</kbd> で、その行に飛ぶ

- 探す文字は正規表現(`def \w+_path` など)
- 小文字だけなら大文字小文字を区別しない。大文字を入れると区別する(スマートケース)
- `.gitignore` にあるファイルと隠しファイルは探さない
- 一覧で <kbd>⌃ Ctrl</kbd> + <kbd>G</kbd> を押すと、打つたびに探し直す方式(live grep)に切り替わる

### 🎯 カーソルの単語で grep

<kbd>␣ Space</kbd> → <kbd>s</kbd> → <kbd>w</kbd>(**s**earch **w**ord)

- <kbd>␣ Space</kbd> → <kbd>s</kbd> → <kbd>g</kbd> と同じだが、`Grep>` にカーソルの下の単語が入った状態で始まる
- そのまま <kbd>Enter</kbd> で探す。直してから探すこともできる
- 使いどころ:メソッド名にカーソルを置いて、使っているところを探すとき

### ↩️ grep の結果を開き直す

<kbd>␣ Space</kbd> → <kbd>s</kbd> → <kbd>r</kbd>(**s**earch **r**esume)

- 最後の grep を、同じ検索語・同じ絞り込みのまま開き直す
- 使いどころ:grep の結果から 1 つ開いて見たあと、次の候補を見に戻るとき

### 🦘 定義へ飛ぶ・戻る

よく使うので、分類なしの 2 打にしています。

| キー | すること |
|---|---|
| <kbd>␣ Space</kbd> → <kbd>j</kbd>(**j**ump) | カーソルの下の名前(クラスやメソッド)の定義へ飛ぶ。ファイルをまたいで飛ぶ(VS Code の Cmd+クリック) |
| <kbd>␣ Space</kbd> → <kbd>b</kbd>(**b**ack) | jump で飛んだ元の場所に戻る |

- カーソルは、名前を使っている側に置く。例:`class CareersController < ApplicationController` の `ApplicationController` の上で <kbd>␣ Space</kbd> → <kbd>j</kbd> → `application_controller.rb` が開く。<kbd>␣ Space</kbd> → <kbd>b</kbd> で元の行に戻る
- 飛んだ先でさらに <kbd>␣ Space</kbd> → <kbd>j</kbd> で奥へ進み、<kbd>␣ Space</kbd> → <kbd>b</kbd> で 1 つずつ戻れる
- <kbd>␣ Space</kbd> → <kbd>b</kbd> は、一覧から飛んだときや <kbd>⌃ Ctrl</kbd> + <kbd>N</kbd> で変更箇所に飛んだときにも戻れる(大きく移る前の場所に戻る)
- LSP がつながっていないファイルでは、ctags の目次(`tags` ファイル)で探す。目次もなければ「タグファイルがない」と出る

### 📖 コードを読む(LSP の一覧)

LSP がつながっているファイルで使います。どれも一覧がプレビュー付きで出て、<kbd>Enter</kbd> でその場所に飛びます。戻るときは <kbd>␣ Space</kbd> → <kbd>b</kbd>。

| キー | 出る一覧 | 使いどころ |
|---|---|---|
| <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>o</kbd>(**o**utline) | このファイルの目次(クラス・メソッド・定数) | 初めて開いたファイルの全体をつかむ。打って絞れば、メソッドへすぐ飛べる |
| <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>s</kbd>(**s**ymbol) | プロジェクト全体のクラス・メソッド | 名前は知っているが、どのファイルにあるか分からないとき。打つたびに探し直す |
| <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>u</kbd>(**u**sages) | カーソルの下のものを使っているところ | このメソッドを変えたら、どこに影響するか |
| <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>i</kbd>(**i**ncoming) | カーソルの下のメソッドを呼んでいるところ(呼び出し元) | 処理の流れを上にたどる |
| <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>c</kbd>(**c**allees) | カーソルの下のメソッドが呼んでいるところ(呼び出し先) | 処理の流れを下にたどる |

Ruby(ruby-lsp)は呼び出し元・呼び出し先(<kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>i</kbd> / <kbd>c</kbd>)に対応していません。代わりに <kbd>␣ Space</kbd> → <kbd>c</kbd> → <kbd>u</kbd> を使います。TypeScript(tsc)は全部使えます。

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

## 🔀 git

| 場面 | キー | すること |
|---|---|---|
| 変更箇所を確かめる | <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>j</kbd>(**j**ump) | 変更箇所を順に飛びながら、git diff のように赤と緑で見る |
| 履歴を見る | <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>l</kbd>(git **l**og) | 開いているファイルの変更履歴 |
| | <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>b</kbd>(git **b**lame) | 開いているファイルの各行を、最後に変えたコミットと並べる |

### ✅ 変更箇所を順に確かめる

<kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>j</kbd>

Claude Code などが変えたところを、git diff を見る代わりに Neovim で確かめます。本物のファイルの上で見るので、コードの色分けも前後のコードもそのままで、気になったらその場で直せます(<kbd>␣ Space</kbd> → <kbd>j</kbd> で定義へ飛ぶこともできる)。

1. <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>j</kbd>:変更箇所が下の一覧(quickfix)に入り、最初の箇所に飛ぶ
2. <kbd>⌃ Ctrl</kbd> + <kbd>N</kbd> / <kbd>⌃ Ctrl</kbd> + <kbd>P</kbd>:次 / 前の変更箇所へ。ファイルをまたいで順に回る
3. <kbd>␣ Space</kbd> → <kbd>q</kbd>(**q**uickfix):下の一覧を閉じて終わる。どの窓にいても閉じられる(`:cclose` と同じ)

確かめている間だけ、変更箇所に色が付きます。普段(自分で編集しているとき)は何も出ません。

```
    ┃ class User < ApplicationRecord
      has_many :post                       ← 赤:変わる前の行(飛んだ箇所だけ)
    ┃ has_many :posts                      ← 緑:今の行
      has_many :comments
```

- 緑:足した行・変えた行(今の中身)。新しいファイルは全部の行
- 赤:変わる前の行。飛んだ先の箇所だけに出て、カーソルを動かすと消える(次に飛ぶとまた出る)
- 行の中で変わった部分は、少し明るい緑と赤になる
- 移るたびに、画面の下に `(2/5) <C-n> 次へ / <C-p> 前へ` のように、今が何番目かとキーが出る。最後まで来ると「最後の箇所です」と出る

対象は、まだ `git add` していない変更と、新しく作ったファイルです。見終わったら、いつもどおりまとめて `git add` します。

<kbd>⌃ Ctrl</kbd> + <kbd>N</kbd> / <kbd>P</kbd> は下の一覧(quickfix)を順に移るキーなので、git の変更箇所でなくても、下の一覧に入っているものなら同じように移れます(Neovim の標準の <kbd>]</kbd> → <kbd>q</kbd> / <kbd>[</kbd> → <kbd>q</kbd> と同じ)。

### 📜 履歴を見る

コードを読んでいて、「これはいつ、なぜこうなったのか」が気になったときに使います。どちらも一覧の右に、そのコミットの差分が出ます。

| キー | 出る一覧 | <kbd>Enter</kbd> で |
|---|---|---|
| <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>l</kbd>(**l**og) | 今のファイルを変えたコミット(新しい順) | そのときの中身を開く |
| <kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>b</kbd>(**b**lame) | 今のファイルの各行と、その行を最後に変えたコミット | その行に飛ぶ |

### 🔄 外で書き換えられたファイルは自動で読み直す

Claude Code が書き換えたファイルを Neovim で開いたままにしていても、新しい中身に変わります。キーは要りません。

- 確かめるのは、Neovim のウィンドウに戻ったとき、別のファイル(バッファ)に移ったとき、4 秒手を止めたとき
- 読み直すと、画面の下に「外で書き換えられたので読み直しました」と出る
- Neovim 側でも同じファイルを編集中(保存していない)だと、どちらを残すか聞かれる

## 📡 ほかのプログラムから話しかける窓口(socket)

Neovim は起動すると、プロジェクトごとに決まった場所に窓口(socket)を開きます。Claude Code などのほかのプログラムは、ここを通して「このファイルのこの行を開いて」と頼めます。キーは要らず、開いただけでは見た目も操作も変わりません。

場所の決め方(外のプログラムはこの規則で同じ場所を計算します):

```sh
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P)   # 起動したディレクトリのプロジェクト
sock=/tmp/nvim-$(id -u)/$(printf %s "$root" | shasum -a 256 | cut -c 1-12).sock
nvim --server "$sock" --remote-send ':e app/models/user.rb<CR>:42<CR>'
```

- 今の Neovim の窓口は `:echo v:servername` で見られる(Neovim が元から開く窓口も並ぶ)
- 同じプロジェクトで Neovim を 2 つ起動すると、先に起動したほうが窓口を持つ。後のほうは何も出さずに開かない
- 起動したあとに `:cd` で移っても、窓口の場所は起動したときのまま
- 窓口から頼めば Neovim に何でも実行させられる。フォルダ `/tmp/nvim-<uid>/` は自分だけが使える(700)ので他のユーザーからはつなげないが、自分のユーザーで動くプログラムならどれでもつなげる。Claude Code には、ファイルと行を開くだけの決まったコマンドを許可し、何でも書ける `--remote-send` をそのまま許可しない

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
| <kbd>␣ Space</kbd> → <kbd>Tab</kbd> | 次のウィンドウへ(順に回る) |

## 🩺 LSP(エラーの表示とコードの移動)

Ruby・TypeScript などのファイルを開くと、LSP のサーバーが見つかればつながります。エラーと警告は行の右に出ます。**サーバーは `install.sh` では入らないので、使う言語ごとに自分で入れます。** 何が要るか、入れ方のヒント、公式のページは [README の「Neovim の LSP」](../README.md#neovim-の-lsp) にあります。

キーは Neovim の標準のものです(自分では割り当てていない)。

| キー | すること |
|---|---|
| <kbd>⇧ Shift</kbd> + <kbd>K</kbd> | カーソルの下のものの説明(型やドキュメント)を出す |
| <kbd>⌃ Ctrl</kbd> + <kbd>]</kbd> | 定義に飛ぶ(<kbd>␣ Space</kbd> → <kbd>j</kbd> と同じ)。戻るのは <kbd>⌃ Ctrl</kbd> + <kbd>O</kbd>(<kbd>␣ Space</kbd> → <kbd>b</kbd> と同じ)。Vim の標準の <kbd>⌃ Ctrl</kbd> + <kbd>T</kbd> は netrw に割り当てたので使えない |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>r</kbd> | 使っているところの一覧 |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>n</kbd> | 名前を変える(使っているところもまとめて) |
| <kbd>g</kbd> → <kbd>r</kbd> → <kbd>a</kbd> | 直し方の候補(コードアクション) |
| <kbd>]</kbd> → <kbd>d</kbd> / <kbd>[</kbd> → <kbd>d</kbd> | 次 / 前のエラー・警告へ |
| <kbd>⌃ Ctrl</kbd> + <kbd>W</kbd> → <kbd>d</kbd> | カーソルの行のエラー・警告を全文で出す |

## 🧩 入れているプラグイン

| プラグイン | 何をするか | 前に使っていたもの |
|---|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | プラグインを入れる・更新する(`:Lazy`) | vim-plug |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | ファイル・最近のファイル・grep・LSP・git の履歴の一覧 | unite.vim、neomru.vim、vimproc |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | 変更箇所を確かめるとき(<kbd>␣ Space</kbd> → <kbd>g</kbd> → <kbd>j</kbd>)に、変わった行と変わる前の行に色を付ける | (なし) |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | LSP のサーバーごとの設定 | syntastic |
| [mini.clue](https://github.com/nvim-mini/mini.clue) | <kbd>␣ Space</kbd> などを押して待つと、続けて押せるキーを出す | (なし) |
| (標準)netrw | ファイルツリー | nerdtree |

プラグインのバージョンは固定していません(`lazy-lock.json` は dotfiles で管理しない)。新しい Mac では、`install.sh` を実行したときの最新が入ります。今の Mac で更新するときは `:Lazy update` を実行します。最新で動かなくなったら、古いバージョンに戻すのではなく、PR で dotfiles の設定を最新に合わせて直します。

ステータスライン(vim-airline の代わり)は、Neovim の標準のものを使っています。ファイル名・変更済みの印・LSP の進み具合・エラーと警告の数・行と列が出ます。ブランチ名は出ません。
