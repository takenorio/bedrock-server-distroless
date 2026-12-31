# 0002. distrolessのstaticイメージに共有ライブラリをコピーする

日本語 | [English](../../en/adr/0002-use-distroless-static-with-copied-libraries.md)

- Status: Accepted
- Date: 2027-01-01

## Context

イメージに含めるファイルは、できるだけ少なくしたい。サーバーは動的リンクのため、実行時にglibcと`libgcc_s`を必要とする。

## Decision

共有ライブラリを含まない`gcr.io/distroless/static-debian13:nonroot`を使う。サーバーに必要なライブラリをビルド用ステージの`ldd`で調べ、それだけをコピーする。

- 両方のステージで、同じバージョンのDebianを使う。
- Filesystem Hierarchy Standardに従い、サーバーを`/opt/bedrock`に置く。
- ベースイメージの一般ユーザーで動かす。Trivyとhadolintがユーザーの明記を検査するため、`USER 65532`と書く。

次の代替案を検討した。

- `cc-debian13`にはライブラリが含まれ、コピーは不要になる。しかし、OpenSSLやlibstdc++など、サーバーの使わないファイルが約22 MB増える。

## Consequences

- 必要なライブラリが増えても、ビルド用ステージにあれば自動で追従する。なければビルドが失敗するので、ビルド用ステージにパッケージを追加する。`dlopen`で読み込むライブラリは`ldd`では見つからない。
- 脆弱性スキャナーは、最終イメージにコピーしたライブラリを見落とすことがある。調べるときは、ビルド用ステージをスキャンする。
- 最終イメージにはシェルがなく、`docker exec ... sh`などは使えない。
- Debianの新しいバージョンには、両方のステージを同時に移行する必要がある。
