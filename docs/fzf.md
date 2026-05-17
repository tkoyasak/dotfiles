# fzf

汎用 fuzzy finder。標準入力からの候補を絞り込んで標準出力に返すだけのシンプルな CLI。

設定: `apps/fzf/default.nix` で `enableZshIntegration` / `enableFishIntegration` 済み。

## キーバインド (shell integration)

| キー      | 動作                                                                                                   |
| --------- | ------------------------------------------------------------------------------------------------------ |
| `Ctrl-T`  | カレント以下のファイル/ディレクトリを選んでコマンドラインに挿入                                        |
| `Ctrl-R`  | shell history を fuzzy 検索して再実行                                                                  |
| `Alt-C`   | サブディレクトリへ `cd` (macOS では `Esc-C` または ghostty の `macos-option-as-alt = true` で `Opt-C`) |
| `**<Tab>` | fuzzy completion (`vim **<Tab>`, `cd **<Tab>`, `kill **<Tab>` など)                                    |

## finder 内のキー

| キー                | 動作                       |
| ------------------- | -------------------------- |
| `Ctrl-J` / `Ctrl-K` | 下/上に移動                |
| `Tab` / `Shift-Tab` | multi-select (`-m` 指定時) |
| `Ctrl-/`            | preview window のトグル    |
| `Enter`             | 決定                       |
| `Esc` / `Ctrl-C`    | キャンセル                 |

## 検索構文

スペース区切りで AND、`|` で OR。

| 記法   | 意味            |
| ------ | --------------- |
| `foo`  | fuzzy match     |
| `'foo` | exact substring |
| `^foo` | prefix match    |
| `foo$` | suffix match    |
| `!foo` | 除外            |

例: `!test .rs$ ^src` → `.rs` で終わり `src` で始まり `test` を含まない

## よく使うワンライナー

```sh
# ファイルを選んで $EDITOR で開く
$EDITOR "$(fzf)"

# git branch を選んで checkout
git checkout "$(git branch --all | fzf | tr -d ' *')"

# プロセスを選んで kill
kill -9 "$(ps -ef | fzf | awk '{print $2}')"

# preview つきでファイルを選ぶ (bat があれば)
fzf --preview 'bat --color=always {}'
```

## fzf-fish (fish plugin)

`apps/fish/default.nix` で導入済み。追加で以下のキーバインドが入る:

| キー         | 動作                                        |
| ------------ | ------------------------------------------- |
| `Ctrl-V`     | variable を検索                             |
| `Ctrl-Alt-F` | ファイル検索 (Ctrl-T 相当だが preview つき) |
| `Ctrl-Alt-L` | git log を検索                              |
| `Ctrl-Alt-S` | git status から候補を出す                   |
| `Ctrl-Alt-P` | プロセスを検索                              |

## 環境変数

```sh
# デフォルトコマンド (Ctrl-T で使う候補のソース)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'

# 共通オプション
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
```
