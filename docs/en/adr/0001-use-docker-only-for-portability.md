# 0001. Use Docker only for portability

English | [日本語](../../ja/adr/0001-use-docker-only-for-portability.md)

- Status: Accepted
- Date: 2027-01-01

## Context

The official Bedrock Dedicated Server is available only for Windows and Linux on x86-64. Other machines, such as Macs with Apple silicon, cannot run it natively.

The server keeps its state in local files and cannot be scaled horizontally, so containers bring few other benefits.

## Decision

Run the Linux version in Docker, using x86-64 emulation where the CPU is different. Portability is the only goal, so keep the setup as small as possible.

## Consequences

- Features that do not serve this goal, such as a management API or automatic backups, are out of scope.
- The README recommends the official server for machines that can run it natively.
- The server runs slower under emulation than it does natively.
