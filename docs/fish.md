# fish

friendly interactive shell。POSIX 非互換だが補完・シンタックスハイライト・履歴検索が標準で強力。

設定: `apps/fish/default.nix`。login shell 切替は `TODO.md` 参照。

## 基本操作

| キー              | 動作                              |
| ----------------- | --------------------------------- |
| `Tab`             | 補完 (候補が複数なら一覧表示)     |
| `↑` / `↓`         | 履歴を前方一致で検索              |
| `Alt-↑` / `Alt-↓` | トークン単位の履歴検索            |
| `Ctrl-R`          | (fzf-fish) 履歴を fuzzy 検索      |
| `Alt-E`           | コマンドラインを `$EDITOR` で編集 |
| `Ctrl-L`          | 画面クリア                        |

入力中にグレーで出る候補 = autosuggestion。`→` または `Ctrl-F` で確定。`Alt-→` で 1 単語ずつ。

## 変数

```fish
set foo bar              # local
set -g foo bar           # global (shell 内)
set -gx PATH $PATH /opt  # export (子プロセスに継承)
set -U foo bar           # universal (全 fish セッション・永続)
set -e foo               # 削除

echo $foo
echo $PATH[1]            # 配列インデックス (1-origin)
count $PATH              # 要素数
```

POSIX と違いすべての変数は配列。`"$foo"` のクォートはあまり意味がない (展開後に分割されない)。

## abbr と alias

```fish
abbr -a gst git status   # スペース押下時に展開される (履歴に展開後が残る)
alias ll 'eza -la'       # function を生成、展開はされない
```

`apps/fish/default.nix` の `shellAbbrs` は `abbr -a` で展開される。

## function

```fish
function greet --description 'say hi'
    echo "hello $argv[1]"
end

funcsave greet           # ~/.config/fish/functions/greet.fish に保存
functions greet          # 定義を表示
functions -e greet       # 削除
```

### event handler

```fish
function on_cd --on-variable PWD
    eza -a
end
```

`apps/fish/default.nix` の `ls_after_cd` がこれ。他に `--on-event`, `--on-signal`, `--on-job-exit` など。

## 制御構文

```fish
if test -f foo.txt
    echo exists
else if test -d foo
    echo dir
else
    echo none
end

for f in *.md
    echo $f
end

while true
    sleep 1
end

switch $os
    case linux
        echo linux
    case '*'
        echo other
end
```

`test` は POSIX `[` 相当。`&&` / `||` の代わりに `; and` / `; or` も使えるが `&&` / `||` も fish 3 以降で OK。

## パイプとリダイレクト

```fish
cmd1 | cmd2
cmd 2>&1 | grep err      # stderr を stdout に
cmd &| grep err          # 上の省略形
cmd >file 2>&1           # OK
cmd >/dev/null ^/dev/null # ^ は古い fish の記法、今は使わない
```

## CDPATH

`apps/fish/default.nix` で `$HOME/ghq/github.com/tkoyasak` / `$HOME/ghq/github.com` を登録済み。`cd dotfiles` のように相対名で飛べる。

## plugin (fisher 形式)

`apps/fish/default.nix` の `plugins` で nix 管理。手動 install は不要。

- **fzf-fish**: `Ctrl-R`, `Ctrl-V`, `Ctrl-Alt-{F,L,S,P}` を追加 (詳細は `docs/fzf.md`)
- **autopair**: `(`, `[`, `"` などのペア自動補完

## 設定ファイル

| ファイル                            | 役割                     |
| ----------------------------------- | ------------------------ |
| `~/.config/fish/config.fish`        | 起動時に毎回読まれる     |
| `~/.config/fish/conf.d/*.fish`      | 同上、複数に分割可       |
| `~/.config/fish/functions/*.fish`   | function 定義 (autoload) |
| `~/.config/fish/completions/*.fish` | 補完定義                 |

home-manager 経由 (`programs.fish.shellInit` 等) で nix 管理しているので直接編集はしない。

## よく使うコマンド

```fish
fish_config            # ブラウザで設定 UI を開く
fish_config theme      # テーマを選ぶ
fish_update_completions # man page から補完を再生成
help                   # ブラウザでマニュアル
type cmd               # cmd が何か (function / builtin / file)
```
