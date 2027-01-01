## Rules
- Do not publish the built image
- Do not commit the settings files in `config/`
- Comment complex code in English and explain why it is needed. Do not comment what is clear from the code itself
- Write source code, commit messages, and pull request titles in English. Follow Conventional Commits
- Do not create a pull request until the user asks for one
- Use the `.yaml` extension for YAML files, not `.yml`
- `README.md` and `docs/en/` are in English, and `README.ja.md` and `docs/ja/` are their Japanese versions. When changing one, including to fix textlint errors, check the other and update it if the meaning, structure, or commands differ. Changes only to Japanese spacing or wording need no English change

## Decision records
Read the related record before making a change:

| Change | Record |
| --- | --- |
| Adding a feature | `docs/en/adr/0001-use-docker-only-for-portability.md` |
| Base image, libraries, paths, or user | `docs/en/adr/0002-use-distroless-static-with-copied-libraries.md` |
| Settings, volumes, startup, or shutdown | `docs/en/adr/0006-store-allowlist-and-permissions-in-a-volume.md` |
| Server download or version | `docs/en/adr/0004-build-the-latest-server-locally.md` |
| Workflows, actions, or Renovate | `docs/en/adr/0005-check-and-update-with-ci-and-renovate.md` |

To change a decision, add a new record and mark the old one as superseded.

## Commands
If the tools are installed, run the checks from the repository root. Run `npm --prefix textlint ci --ignore-scripts` first for textlint:

```bash
hadolint Dockerfile
shellcheck setup.sh
ryl check .
npm --prefix textlint run lint
arbitre --profile pedantic --strict-exit
trivy filesystem --config .github/trivy/trivy.yaml .
```

- textlint checks the Japanese documents. `npm --prefix textlint run lint:fix` fixes spacing and spelling automatically
- After changing `Dockerfile` or `compose.yaml`, build the image and start the server locally, because CI does not
- After changing `.github/renovate.json`, run `npx --yes --package renovate -- renovate-config-validator --strict`
- After changing an action in `uses:`, run `gh actions-lock`
- Do not edit `.github/workflows/actions.lock` by hand
