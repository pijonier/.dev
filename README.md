# Pigeonnier — `.dev`

Dev workspace orchestrator for the [pijonier](https://github.com/pijonier) organization.
**Pigeonnier** runs your dev containers and coding agents from anywhere: one server on your host,
a native app on every device.

## What's in here

| File / folder | Purpose |
| --- | --- |
| `.devcontainer/` | Devcontainer (`org-workspace` clones the org repos) |
| `.claude/commands/commit.md` | `/commit` slash command |
| `.vscode/settings.json` | Shared editor settings |
| `pijonier.code-workspace` | Multi-root VS Code workspace |
| `AGENTS.md` | Canonical AI / agent rules for all pijonier repos |

## Quick start — GitHub Codespaces

Open a Codespace on `pijonier/.dev` directly from GitHub. The `org-workspace` feature clones the
org's repos (see `.devcontainer/devcontainer.json`) into `/workspaces/<repo>` automatically.

## Quick start — local

```bash
mkdir pijonier && cd pijonier
gh repo clone pijonier/.dev
code .dev/pijonier.code-workspace
```

Reopen `.dev` in the devcontainer — sibling repos are cloned automatically by the
`org-workspace` feature.

## Secrets

The repositories are public: cloning, building and testing need no secret. The maintainer's own
container loads a GitHub token from an OpenBao server through the
[`openbao-env`](https://github.com/helpers4/devcontainer/tree/main/src/openbao-env) feature. That
server is not reachable from elsewhere: the feature then prints a one-line warning and loads
nothing. To use your own server, set `BAO_ADDR`, `BAO_ROLE_ID` and `BAO_SECRET_ID` (Codespaces
secrets work), or drop the feature from your copy of `devcontainer.json`.

## Verifying the environment

```bash
bash .devcontainer/test-container.sh
```

When a new repository is added to the organization, nothing needs to change here: the
`org-workspace` feature discovers the org's repos and updates `pijonier.code-workspace` for you.

## License

[AGPL-3.0-or-later](LICENSE).
