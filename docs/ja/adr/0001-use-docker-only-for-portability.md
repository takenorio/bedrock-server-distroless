# 0001. Dockerは動かせる環境を広げるためだけに使う

日本語 | [English](../../en/adr/0001-use-docker-only-for-portability.md)

- Status: Accepted
- Date: 2027-01-01

## Context

公式のBedrock Dedicated Serverは、x86-64のWindowsとLinux向けにのみ提供されている。AppleシリコンのMacなど、ほかの環境ではそのまま動かせない。

サーバーは状態をローカルのファイルに保存し、水平方向のスケールもできない。そのため、コンテナで動かすほかの利点は少ない。

## Decision

Linux版をDockerで動かし、CPUが異なる環境ではx86-64のエミュレーションを使う。目的は動かせる環境を広げることだけとし、構成をできるだけ小さく保つ。

## Consequences

- 管理用APIや自動バックアップなど、この目的に関係しない機能は対象外とする。
- そのまま動かせる環境では公式サーバーを使うことを、READMEで勧める。
- エミュレーションで動かすと、そのまま動かすより遅い。
