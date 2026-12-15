# Mac でローカルにすぐ遊ぶ

Docker Desktop がインストール済みの Mac なら、リポジトリを取得してスクリプトを 1 本実行するだけで遊べます。

## 最短手順 (Docker)

```bash
git clone https://github.com/8gaU8/terraforming-mars.git
cd terraforming-mars
./scripts/play-local.sh
```

スクリプトは次を行います。

1. Docker Desktop が起動していなければ起動し、準備完了まで待つ
2. `docker compose up -d --build` でイメージをビルドしてコンテナを起動する(初回は数分かかります)
3. サーバーが応答するまで待ち、ブラウザで `http://localhost:8080/new-game` を開く

### その他のコマンド

| コマンド | 内容 |
| --- | --- |
| `./scripts/play-local.sh` または `start` | ビルドして起動し、ブラウザを開く |
| `./scripts/play-local.sh stop` | 停止する(セーブデータは残る) |
| `./scripts/play-local.sh restart` | 停止してから起動し直す(コードを更新した後もこれ) |
| `./scripts/play-local.sh logs` | サーバーログを表示する |
| `./scripts/play-local.sh status` | コンテナの状態を表示する |
| `./scripts/play-local.sh reset` | 停止して **セーブデータも削除** する |

ポート 8080 が使用中なら、別のポートを指定できます。

```bash
TM_PORT=3000 ./scripts/play-local.sh
```

ゲームは Docker ボリューム `tm-db` に保存されるので、停止や Mac の再起動をしても続きから遊べます。
コンテナは `restart: unless-stopped` なので、Docker Desktop が起動していれば自動で立ち上がります。

## ソロで世代数の上限をなくす

新規ゲーム画面で Solo を選ぶと、オプションに **Unlimited generations solo mode**(日本語表示では「世代数無制限ソロモード」)が出ます。

- オンにすると、世代数の上限がなくなり、火星のテラフォーミングが完了しても TR が 63 に達しても、ゲームは自動では終わりません。
- 終えたいときは、アクションの選択肢にある **End the game after this generation**(日本語表示: 「この世代の終わりにゲームを終了する」)を選びます。
  その場でパスし、この世代の生産フェイズと最終緑化の後にゲームが終了します。
- 勝敗は終了時点で判定します。火星のテラフォーミングが完了していれば勝利(Venus や Moon の完了を必須にするオプションを使っている場合はそれも含む)、
  **63 TR solo mode** と併用しているなら TR が 63 以上で勝利です。満たしていなければ敗北で、最終緑化もありません。

## Docker を使わない場合 (mise)

Docker を使わずに動かす場合は、[mise](https://mise.jdx.dev/) で Node.js を入れます。バージョンはリポジトリの `mise.toml` で指定済みです。

```bash
brew install mise
cd terraforming-mars
mise trust
mise install          # mise.toml にある Node.js 26 をインストール
mise exec -- npm ci
mise exec -- npm run build
mise exec -- npm start
```

起動したら `http://localhost:8080/new-game` を開きます。セーブデータはリポジトリ内の `db/` に保存されます。
