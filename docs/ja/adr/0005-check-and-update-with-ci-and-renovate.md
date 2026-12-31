# 0005. GitHub Actionsで検査し、Renovateで更新する

日本語 | [English](../../en/adr/0005-check-and-update-with-ci-and-renovate.md)

- Status: Accepted
- Date: 2027-01-01

## Context

ファイルの誤りやシークレットの混入を、PRをマージする前に見つけたい。CIで使うActionも、定期的に更新する必要がある。

イメージをビルドすると、Microsoftの公式サーバーのバイナリがダウンロードされる。起動を確認するには、そのバイナリを実行することになる。

## Decision

**範囲**

- 公式のバイナリをCIでダウンロード・実行しないように、イメージのビルドとサーバーの起動はおこなわない。
- すべてのPRに必要な検査は、`ci.yaml`の1つのジョブにまとめる。
- 起動条件が異なる検査だけ、ワークフローを分ける。タイトルの検査は、タイトルの編集時にも動かす。日本語の文書とRenovateの設定の検査は、関係するファイルの変更時だけ動かす。
- すべてのジョブを`ubuntu-26.04`で動かす。バージョンを固定すれば、`ubuntu-latest`が新しいリリースに移るときの予期しない変化を避けられる。

**検査**

| 対象 | ツール |
| --- | --- |
| `Dockerfile` | hadolint |
| `setup.sh` | ShellCheck |
| YAMLファイル | ryl |
| 日本語の文書 | textlint |
| ワークフロー | arbitre（最も厳しい`pedantic`プロファイルを使い、警告でも失敗させる） |
| `renovate.json` | `renovate-config-validator` |
| 設定の不備とシークレットの混入 | Trivy |
| PRのタイトル | [Conventional Commits](https://www.conventionalcommits.org/ja/)の形式（変更の種類を履歴から読み取れるようにするため） |

リンターとスキャナーは、各ツールの公式Actionを使う。公式ActionがないShellCheckはランナーに含まれるものを使い、textlintはnpmでインストールする。textlintとルールのバージョンは`textlint/package-lock.json`で固定する。`renovate-config-validator`はnpxで実行し、バージョンをワークフローに書いて固定する。

**更新**

- `uses:`にはバージョンのタグを書く。コミットは、`gh actions-lock`が生成する`actions.lock`で固定する。
- Action、npmパッケージ、ワークフローに書いたRenovateのバージョンはRenovateで更新し、公開から7日以上たったものを土曜に取り込む。minorとpatchは自動マージする。ただし、0.xのバージョンは除く。
- 自動マージにはGitHubの機能を使わず、Renovate自身にマージさせる。GitHubの機能は必須チェックしか待たないが、Renovateは一部のファイルでだけ動く検査も含めて、すべてのチェックを待つためである。

次の代替案を検討した。

- miseを使えば、手元とCIでツールのバージョンが揃う。しかし、小さなリポジトリに2つのファイルと、もう1つのツールが加わる。
- yamllintはrylより広く使われている。しかし、既定のルールではワークフローの正しい書き方にも警告が出る。rylにはGitHub Actions用のプリセットがある。

## Consequences

- ビルドや起動の失敗は、CIでは見つからない。ダウンロード用APIの変更や、サーバーの新しいリリースによるものも含む。`Dockerfile`や`compose.yaml`を変更したら、イメージをビルドしてサーバーを起動し、クライアントから接続して確認する。
- 一部のファイルでだけ動く検査は、GitHubの必須チェックに指定しない。ワークフローが動かないと必須チェックが保留のままになり、マージできなくなる。
- CIのツールのバージョンは、手元に入れたものと異なることがある。
- ベースイメージのタグにはバージョン番号がないため、Renovateでは更新されない。`docker compose build --pull`で更新する。
