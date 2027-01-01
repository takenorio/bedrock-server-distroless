# Dockerで動かすBedrock Dedicated Server

日本語 | [English](README.md)

> Minecraftの公式製品ではありません。MojangとMicrosoftの承認は受けておらず、両社とは関係ありません。

Appleシリコン搭載のMacなど、そのままでは動かせない環境で、Minecraft公式の
[Bedrock Dedicated Server](https://www.minecraft.net/en-us/download/server/bedrock)を動かすためのファイル一式です。

## 目的

公式サーバーは、x86-64のWindowsとLinux向けにのみ提供されています。
このプロジェクトでは、Linux版をDockerで動かします。CPUが異なる環境では、x86-64のエミュレーションを使います。

目的はこれだけです。公式サーバーをそのまま動かせる環境では、そちらの利用を検討してください。

- イメージの中身は、[distroless](https://github.com/GoogleContainerTools/distroless)のベースイメージに、サーバーと必要な共有ライブラリを加えたものだけです。
- サーバーは一般ユーザーで動作します。
- 設定には、サーバー本来の設定ファイルとコンソールのコマンドをそのまま使います。

ビルド済みのイメージは提供していません。各自でビルドすると、公式サイトから最新版のサーバーがダウンロードされます。
サーバー本体には[Minecraft EULA](https://www.minecraft.net/en-us/eula)が適用されます。イメージを再配布しないでください。

## 前提条件

このREADMEは、サーバーとプレイヤーが同じネットワークにいる場合を想定しています。インターネット経由で遊ぶための設定は扱いません。

動作確認は、Appleシリコン搭載のMacでのみおこなっています。

次の環境が必要です。

- DockerとDocker Compose
- `linux/amd64`のコンテナを動かせる環境（AppleシリコンのMacではDocker Desktopなど）

## はじめかた

### 1. 設定ファイルを作成する

```bash
./setup.sh
```

`config/server.properties`が作成されます。すでにファイルがある場合は変更されません。

### 2. 設定ファイルを編集する

`config/server.properties`で、`server-public-ip`の行頭の`# `を外します。値には、Dockerを動かす端末のローカルIPアドレスを設定します（例: `server-public-ip=192.168.1.10`）。

- 名前に「public」とありますが、サーバーがプレイヤーに知らせる接続先のアドレスです。グローバルIPアドレスは設定しません。
- 設定しないと、プレイヤーが接続できないコンテナ内のアドレスを知らせてしまいます。

### 3. サーバーを起動する

```bash
docker compose up -d --build
```

### 4. コンソールで初期設定をする

[コンソール](#コンソール)を開き、プレイヤーごとに参加を許可して、サーバーの識別鍵を保存します。

```text
allowlist add <ゲーマータグ>
serveridentity save
```

この操作は一度だけで済みます。最初の許可リストは空なので、プレイヤーを追加するまで誰も参加できません。鍵を保存しないと、起動のたびに別のサーバーとして扱われ、プレイヤーは毎回サーバーを信頼し直す必要があります。

### 5. 接続する

Minecraftで、`server-public-ip`に設定したアドレスとポート`19132`を指定してサーバーを追加します。

接続できない場合は、同じネットワークの別の端末で次を実行します。JSONが返ってくれば、サーバーに届いています。

```bash
curl http://192.168.1.10:19132/v1/join
```

返ってこない場合は、ファイアウォールでポート`19132`の**TCPとUDPの両方**が許可されているかを確認します。TCPは接続の開始に、UDPはゲームの通信に使われます。
返ってくる場合は、`server-public-ip`、UDPのポート`19132`、許可リスト（`allowlist list`）を確認します。

## コンソール

```bash
docker compose attach bedrock
```

コンソールから抜けるには、`Ctrl-P`に続けて`Ctrl-Q`を押します。**`Ctrl-C`では抜けられません。**

| コマンド | 説明 |
| --- | --- |
| `allowlist add <ゲーマータグ>` | プレイヤーの参加を許可する |
| `allowlist remove <ゲーマータグ>` | プレイヤーを許可リストから外す |
| `allowlist list` | 許可リストを表示する |
| `op <ゲーマータグ>` | 接続中のプレイヤーをオペレーターにする |
| `serveridentity save` | サーバーの識別鍵を保存する |
| `stop` | ワールドを保存してサーバーを停止する |

## サーバーの停止

**必ずコンソールで`stop`を実行してください。** サーバーはDockerの停止シグナルでは正常に終了しません。
動作中に`docker compose stop`、`down`、`restart`を実行すると、強制終了になります。

もう一度起動するには、次を実行します。

```bash
docker compose up -d
```

## 設定の変更

`config/server.properties`を編集し、コンソールで`stop`を実行してから、もう一度起動します。
各項目の説明は、[公式の一覧](https://learn.microsoft.com/minecraft/creator/documents/bedrockserver/server-properties)（英語）にあります。

- ファイルに書かれていない項目には、サーバーの既定値が使われます。
- `server-port`を変更する場合は、`compose.yaml`の`ports`も変更します。

## サーバーの更新

通常、クライアントとサーバーのバージョンを揃える必要があります。まず、最新版のサーバーでイメージをビルドします。

```bash
docker compose build --pull --no-cache
```

`--no-cache`は必須です。付けないと、Dockerは以前にダウンロードしたサーバーを再利用することがあります。

次に、コンソールで`stop`を実行してから、新しいバージョンを起動します。

```bash
docker compose up -d
```

## データ

サーバーのデータは、Dockerのボリュームに保存されます。サーバーを更新しても、コンテナを削除しても残ります。

| ボリューム | 内容 |
| --- | --- |
| `access` | 許可リストと、オペレーターなどの権限 |
| `keys` | 識別鍵 |
| `worlds` | ワールド |

> **警告:** `docker compose down -v`を実行すると、すべてのボリュームが削除されます。

## 変更の提案

- PRのタイトルは英語で、[Conventional Commits](https://www.conventionalcommits.org/ja/)の形式で書いてください（例: `fix: correct the volume path`）。
- CIではイメージをビルドしません。PRを作る前に、手元でイメージをビルドし、サーバーの起動を確認してください。

設計の理由は、[ADR](docs/ja/adr)に記録しています。

## ライセンス

このリポジトリのファイルは[MITライセンス](LICENSE)で提供します。
ビルド時にダウンロードされるMinecraftのサーバー本体は対象外です。
