# television (tv)

Rust 製の fuzzy finder。fzf と違い「channel」という単位で source / preview / 出力フォーマットがプリセット化されている。

設定: `apps/television/default.nix` で `enableZshIntegration` / `enableFishIntegration` 済み。

## fzf との違い

|                   | fzf                     | tv                            |
| ----------------- | ----------------------- | ----------------------------- |
| 入力              | stdin のみ              | channel (プリセット) or stdin |
| preview           | フラグで指定            | channel に組み込み            |
| 設定              | 環境変数 / フラグ       | TOML + channel ファイル       |
| shell integration | Ctrl-T / Ctrl-R / Alt-C | 同上 (channel を呼ぶ)         |

雑に言うと **fzf = 部品**、**tv = 完成品**。

## 起動

```sh
tv                  # デフォルト channel (files)
tv files            # ファイル検索
tv dirs             # ディレクトリ検索
tv git-log          # git log
tv git-branch       # ブランチ
tv git-diff         # 差分
tv git-repos        # ghq 風のリポジトリ一覧
tv env              # 環境変数
tv bash-history     # shell history
tv docker-images    # docker images
tv text             # grep ライク
```

ad-hoc に source を渡すこともできる:

```sh
echo -e "a\nb\nc" | tv
tv --source-command 'fd --type f'
```

## channel 内のキー

| キー                                 | 動作                                    |
| ------------------------------------ | --------------------------------------- |
| `↑` / `↓` または `Ctrl-P` / `Ctrl-N` | 移動                                    |
| `Tab`                                | multi-select                            |
| `Ctrl-T`                             | channel を切り替え (起動中に切替できる) |
| `?`                                  | ヘルプ                                  |
| `Enter`                              | 決定                                    |
| `Esc`                                | キャンセル                              |

## channel のリスト / 更新

```sh
tv list-channels                # 現在利用可能な channel
tv update-channels              # github から最新の channel prototype を pull
```

channel の実体は TOML ファイル。`~/.config/television/cable/*.toml` に置かれる (`update-channels` で取得される)。自作も可能。

## 設定

設定ファイル: `~/.config/television/config.toml`

home-manager の `programs.television.settings` で nix 管理できる (現状未設定)。よくいじる項目:

```toml
[ui]
use_nerd_font_icons = true
ui_scale = 100

[keybindings]
quit = ["esc", "ctrl-c"]
```

## カスタム channel の最小例

`~/.config/television/cable/notes.toml`:

```toml
[metadata]
name = "notes"
description = "search markdown notes"

[source]
command = "fd --type f -e md . ~/notes"

[preview]
command = "bat --color=always {}"
```

→ `tv notes` で起動できる。

## 注意点

- shell integration の `Ctrl-T` などは fzf と競合する。両方 enable していると後勝ち。`apps/television/default.nix` 側を後で読み込むと tv が勝つ。
- preview を切りたいなら channel の TOML で `[preview]` を消すか、`config.toml` で `show_preview_panel = false`。

詳細は [television docs](https://alexpasmantier.github.io/television/) を参照。
