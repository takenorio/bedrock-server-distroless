# 0005. Check with GitHub Actions and update with Renovate

English | [日本語](../../ja/adr/0005-check-and-update-with-ci-and-renovate.md)

- Status: Accepted
- Date: 2027-01-01

## Context

Mistakes in the files and leaked secrets should be found before a pull request is merged. The actions used in CI also need regular updates.

Building the image downloads Microsoft's official server binary, and checking that it starts means running that binary.

## Decision

**Scope**

- Do not build the image or start the server in CI, so that the official binary is not downloaded or run there.
- Run the checks that apply to every pull request in one job in `ci.yaml`.
- Give a check its own workflow only when it needs a different trigger. The title check also runs when a title is edited. The checks of the Japanese documents and the Renovate settings run only when related files change.
- Run every job on `ubuntu-26.04`. A fixed version avoids unexpected changes when `ubuntu-latest` moves to a new release.

**Checks**

| Target | Tool |
| --- | --- |
| `Dockerfile` | hadolint |
| `setup.sh` | ShellCheck |
| YAML files | ryl |
| Japanese documents | textlint |
| Workflows | arbitre, with the strictest profile (`pedantic`), failing on warnings too |
| `renovate.json` | `renovate-config-validator` |
| Misconfigurations and secrets | Trivy |
| Pull request titles | [Conventional Commits](https://www.conventionalcommits.org/), so that the history shows the type of each change |

Use the official action of each linter and scanner. ShellCheck and textlint have none. Use the ShellCheck included in the runner, and install textlint with npm. Pin the versions of textlint and its rules in `textlint/package-lock.json`. Run `renovate-config-validator` with npx, and pin its version in the workflow.

**Updates**

- Write version tags in `uses:`, and pin their commits in `actions.lock`, which `gh actions-lock` generates.
- Let Renovate update the actions, the npm packages, and its own version in the workflow on Saturdays, at least 7 days after a release. Merge minor and patch updates automatically, except for versions 0.x.
- Let Renovate merge the updates itself instead of using the auto-merge of GitHub, which waits only for required status checks. Renovate waits for all checks, including those that run only for some files.

Alternatives considered:

- mise would keep the tool versions the same locally and in CI. However, it adds two files and another tool to a small repository.
- yamllint is more widely used than ryl. However, its default rules warn about valid workflow syntax, while ryl has a preset for GitHub Actions.

## Consequences

- CI does not find build or startup failures, including those caused by a change in the download API or a new server release. After changing `Dockerfile` or `compose.yaml`, build the image, start the server, and connect with a client.
- The checks that run only for some files must not be required status checks on GitHub. A skipped workflow leaves a required check pending and blocks the merge.
- The tools in CI can have different versions from those installed locally.
- The base image tags have no version numbers, so Renovate does not update them. `docker compose build --pull` does.
