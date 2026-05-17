# jujutsu (jj)

Git 互換バックエンドを持つ新世代 VCS。`apps/jujutsu/default.nix` で導入済み。

## Git との考え方の違い

|                  | Git                               | jj                                        |
| ---------------- | --------------------------------- | ----------------------------------------- |
| working copy     | 未追跡 / staged / modified の三層 | 常に commit (`@`) として記録される        |
| index (staging)  | あり                              | なし。`jj squash -i` で代用               |
| branch           | ref が HEAD を追従                | `bookmark` (任意位置の名前付きポインタ)   |
| anonymous branch | 不可 (detached HEAD)              | 通常運用 (change id で識別)               |
| reflog           | branch 単位                       | `operation log` (全操作対象、`jj op log`) |
| conflict         | 解決するまで commit 不可          | conflict のまま commit 可能               |
| rebase           | 子孫の追従は手動                  | 自動追従                                  |

## ID の概念

- **change id** (`k`, `m`, `r` などで始まる): commit を rebase/amend しても不変
- **commit id** (Git の SHA): 内容が変わると別物

`jj log` の左カラムが change id、右が commit id。普段は change id を使う。

`@` = working copy commit、`@-` = その親、`@--` = 親の親。

## セットアップ

```sh
jj git init --colocate          # 既存 git repo に jj を併設 (.git をそのまま使う)
jj git init --git-repo .        # 上と同じ
jj git clone <url>              # 新規 clone
```

`--colocate` だと `.git` と `.jj` が共存し、git コマンドもそのまま使える。

## 日常コマンド

```sh
jj st                           # 状態
jj log                          # tree
jj log -r 'all()'               # 全 commit
jj diff                         # @ の変更
jj diff -r <id>                 # 特定 commit の変更

jj new                          # @ を親に新しい空 commit を作る (= 区切る)
jj new <id>                     # <id> を親に
jj new <id1> <id2>              # merge commit

jj describe -m "msg"            # @ の説明 (= commit message) を更新
jj commit -m "msg"              # describe + new の糖衣

jj edit <id>                    # working copy を <id> に移動 (= その commit を編集対象に)
jj abandon <id>                 # commit を捨てる

jj squash                       # @ の変更を親に押し込む
jj squash -i                    # 対話的 (git add -p 相当)
jj squash --into <id>           # 任意の祖先に押し込む
jj split                        # @ を 2 つに分ける (-i で対話)
```

## bookmark (= Git の branch)

```sh
jj bookmark list                # 一覧
jj bookmark create main         # @ に main を作る
jj bookmark set main -r <id>    # main を移動 (--allow-backwards で後退可)
jj bookmark delete main
jj bookmark track main@origin   # remote bookmark を追跡
```

`@` が動いても bookmark は自動で追従しない。push 前に `jj bookmark set` で位置を合わせる。

## rebase

```sh
jj rebase -d <dest>             # @ とその子孫を <dest> の上へ
jj rebase -s <src> -d <dest>    # <src> 以下を <dest> の上へ
jj rebase -r <rev> -d <dest>    # <rev> 単体だけ移動 (子孫は元の場所)
```

conflict が出ても commit には残るので、後で `jj edit` して解決すれば良い。

## undo

```sh
jj op log                       # 全操作の履歴
jj op restore <op-id>           # その時点に戻す
jj undo                         # 直前の操作を打ち消す (= op restore @-)
```

git の `reflog` + `reset` より遥かに安全で強力。

## git remote 連携

```sh
jj git fetch
jj git push                     # tracked な bookmark を push
jj git push -b main             # main だけ
jj git push --change @          # @ に自動で push-XXXX bookmark を作って push (PR 駆動向け)
```

## revset (commit を指す式言語)

```sh
jj log -r 'main..@'             # main にない commit
jj log -r 'author(tkoyasak)'    # 自分の commit
jj log -r 'description(fix)'    # message に fix を含む
jj log -r '@ | @-'              # 複数
jj log -r 'trunk()..@'          # trunk から自分まで
```

`jj help -k revsets` で全演算子。

## conflict

conflict は `<<<<<<<` マーカーが入った状態の commit として残る。

```sh
jj resolve                      # マージツールで解決
jj resolve --list               # conflict 中のファイル一覧
```

解決後 `jj squash` で親に押し込んでも、`jj new` で次に進んでも良い。

## おすすめワークフロー

1. `jj new` で空 commit を作る (= 作業開始)
2. ファイルを編集 → 自動で `@` に乗る
3. `jj describe -m "..."` で説明を書く
4. 区切りが来たら `jj new` で次の commit へ
5. push したくなったら `jj bookmark set main -r @-` → `jj git push`

mistake したら `jj undo` か `jj op restore`。

## 参考

- 公式: https://jj-vcs.github.io/jj/
- tutorial: `jj help -k tutorial`
- revset: `jj help -k revsets`
- template: `jj help -k templates` (`jj log` の表示カスタマイズ)
