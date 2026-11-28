# AGENTS.md — Pijonier `nid`

This repository is the **shared workspace** for the pijonier organization. Every pijonier
repository inherits these rules; per-repo `AGENTS.md` files only add project-specific details.

**Pijonier** runs your dev containers and coding agents from anywhere: one server on your host,
a native app on every device. The command-line client is `pij`.

## Public and generic

Everything in this organization is public, under AGPL-3.0-or-later, and meant to be used by
anyone on their own machines.

- **Nothing confidential**: no token, key, password, private URL or personal data, in code, tests,
  fixtures, docs, issues, pull requests or commit messages. Tests run on made-up payloads.
- **Nothing specific to one person's setup**: no host name, account, organization or path of the
  maintainer's machines in code, defaults or docs. What a setup needs is configuration, with a
  neutral default and a neutral example (`example-host`, `acme`).
- **Optional integrations stay optional**: a secrets store, an identity server, a task source or a
  folder mounted into the containers is something a user turns on, never something the tool
  assumes.

## Language

**All content in all pijonier repositories must be in English** — code, comments, doc-comments,
commit messages, issues, pull requests, specs, and configuration. The text of an app's interface
is translated; English is its source.

## Code Comments

Write comments for someone reading the code cold — they never see the diff or the previous
version, only what's in front of them. Describe what the code *is* and *why* it's that way,
never what changed to get there.

- ❌ `contents: write # was read-only — this job now also commits X`
- ✅ `contents: write # commits X`

If a comment needs "was"/"before"/"previously"/"now" (or a timestamp: "as of writing", "since
last month") to make sense, that content belongs in the commit message or PR description, not
the code — it rots the moment someone reads the file without the diff in front of them.

## Scope

- VS Code multi-root workspace (`pijonier.code-workspace`)
- devcontainer setup (`.devcontainer/`)
- shared AI / agent guidance

This repository contains **no product runtime code** — it is configuration and documentation only.

### Project structure

```
nid/
├── .devcontainer/
│   ├── devcontainer.json       # Cross-repo dev environment (org-workspace clones siblings)
│   └── test-container.sh       # Environment self-check
├── .claude/commands/commit.md  # /commit slash command
├── .vscode/settings.json       # Shared editor settings
├── pijonier.code-workspace     # Multi-root workspace + shared settings
├── commit-convention.json      # Full type→emoji mapping
├── scopes.json                 # Allowed commit scopes for this repo
├── AGENTS.md                   # This file (canonical org-wide rules)
├── CLAUDE.md                   # Claude Code-specific context (imports this file)
├── README.md
└── LICENSE                     # AGPL-3.0-or-later
```

## Workspace structure

All repositories are cloned as siblings under `/workspaces/` by the `org-workspace` devcontainer
feature (`.devcontainer/devcontainer.json`) — only `nid` itself is bind-mounted from the host.
This is what makes the devcontainer work identically on a local checkout and on GitHub Codespaces,
which only ever checks out the one repo you launch the codespace from.
`pijonier.code-workspace` is kept up to date by the same feature.

| Path | Repo | Purpose |
| --- | --- | --- |
| `/workspaces/nid` | `pijonier/nid` | Orchestration workspace + devcontainer + canonical agent rules |
| `/workspaces/.github` | `pijonier/.github` | Org profile and org-wide GitHub defaults |

Product repositories appear next to them as they are created.

## Devcontainer — available tools

The container is self-contained; no host toolchain installation is needed.

- Rust through `rustup` (each repo pins its toolchain in `rust-toolchain.toml`)
- GTK 4 and libadwaita development files, `flatpak`, and a virtual display (`xvfb`) to run and
  look at the GNOME app
- Node.js 26 (from the base image)
- Docker, with a daemon of its own (Docker in Docker): the server's tests run real containers
  there, never on the host's daemon
- The reference devcontainer CLI (`devcontainer`)
- `gh` CLI
- `git-absorb`
- `auto-header`: license headers (AGPL-3.0-or-later) for new source files
- Claude Code (CLI + VS Code extension) with Remote Control enabled — `claude-rc status` inside
  the container
- `org-workspace`: clones the org repos into `/workspaces` and keeps the `.code-workspace` file up
  to date

Add the toolchains a new platform needs (Android, Windows, Sailfish) to
`.devcontainer/devcontainer.json` when its first repository needs them.

## Secrets (OpenBao)

On the maintainer's host, the org secrets come from OpenBao through `openbao-env`
(`kv/orgs/pijonier`) and are already in every process's environment; `openbao-env status` lists
the key names. Never write a secret into a file of a repository.

The container's own OpenBao token can only read. To write a secret (a new token, a key you just
created), ask the user for a short-lived write grant, then:

```bash
. /dev/shm/bao-grant/org.env   # BAO_ADDR + BAO_TOKEN: short-lived, kv/orgs/pijonier read/write
printf %s "$VALUE" | bao kv patch -mount=kv orgs/pijonier NAME=-   # value on stdin, never an argument
bao kv metadata patch -mount=kv -custom-metadata=expires.NAME=YYYY-MM-DD orgs/pijonier   # when it expires
openbao-env refresh            # reload the environment
```

Never print a token or a value, and tell the user when you are done so they can end the grant
early. Elsewhere (Codespaces, a contributor's machine), ask the user to write the secret.

## Rules

- Treat this repository as configuration/documentation only — no product runtime code, packages,
  or build outputs.
- Do not duplicate per-repo agent rules — they live in each repo's own `AGENTS.md`.
- Add future repositories as siblings of `nid/`, not nested inside it. Nothing to update by hand:
  `org-workspace` discovers the org repos and keeps `pijonier.code-workspace` up to date (tune
  its options in `.devcontainer/devcontainer.json`).
- Do not implement the product plan here unless the task is explicitly about shared tooling.

## Commit conventions

Format: `type(scope): <emoji> description`
([Conventional Commits](https://www.conventionalcommits.org/) + [gitmoji](https://gitmoji.dev))

- Description ≤72 chars, lowercase, imperative mood, no trailing period
- Exactly ONE emoji, between the colon and the description
- Several logical changes → one dominant type in the subject, a bullet list in the body

| Type | Emoji | Alternatives | When |
| ---- | ----- | ------------ | ---- |
| `feat` | ✨ | 🚸 UX · ♿️ a11y · 🌐 i18n · 💬 text | New feature |
| `fix` | 🐛 | 🚑️ hotfix · 🔒️ security · 🩹 trivial · 🥅 errors · 🚨 warnings · ✏️ typo | Bug fix |
| `docs` | 📝 | 💡 comments · 📄 license | Documentation |
| `refactor` | ♻️ | 🎨 structure · 🔥 remove · ⚰️ dead code · 🚚 move/rename | Refactor |
| `test` | ✅ | 🧪 failing · 💚 fix CI | Tests |
| `chore` | 🔧 | 🙈 gitignore · 🔖 release · 📌 pin deps · 🩺 healthcheck | Maintenance |
| `perf` | ⚡️ | | Performance |
| `style` | 💄 | 🎨 code style | Style |
| `ci` | 👷 | 💚 fix CI | CI/CD |
| `build` | 📦️ | ➕ add · ➖ remove · ⬆️ upgrade · ⬇️ downgrade dep | Build |
| `revert` | ⏪️ | | Revert |

Machine-readable source: `commit-convention.json` at this repo's root (also read by the
`/commit` slash command).

### Allowed scopes

Scopes live in `scopes.json` at this repo's root (machine-readable source of truth, also read by
the `/commit` slash command and mirrored in `.vscode/settings.json`):

| Scope | Maps to |
| --- | --- |
| `workspace` | `pijonier.code-workspace`, root-level config |
| `devcontainer` | `.devcontainer/` |
| `ai` | Agent guidance (`AGENTS.md`, `CLAUDE.md`, `.claude/`), prompt files |
| `docs` | `README.md` and other documentation |
| `deps` | Dependency bumps |
| `ci` | `.github/workflows/` (if any) |

**Do not use a scope outside this list.** If a new top-level concern is added, update
`scopes.json` (and this table) and `.vscode/settings.json` together.

```text
docs(docs): 📝 document the local devcontainer quick start
chore(devcontainer): 🔧 add the android toolchain to the devcontainer
```

## Git Workflow

Default policy — nuanced, not a hard rule: ask if a specific task calls for
something different, but absent other instructions:

1. **Branch** — work on a branch, never directly on `main`. Create the branch
   (`git checkout -b <name>`) *before* the first commit — never commit while
   on `main` and rename the branch afterward, since that can leave the
   branch's upstream tracking pointed at `origin/main` and let a later push
   land directly on `main` unnoticed. Group related changes on the same
   branch instead of opening a new one per small change.
2. **Commit** — one commit per subject, Conventional Commits format mandatory
   (see Commit conventions above).
3. **Push** — only once it looks safe to do so; a human review of the diff
   first is recommended for anything non-trivial. Ask if unsure.
4. **Pull Request** — open one once pushed.
5. **Merge** — never merge. Merging is always a human decision.

A narrow, temporary carve-out (e.g. "push straight to `main` for this one fix")
may be granted in conversation for a specific piece of work — treat it as
scoped to exactly what was said, never as a standing precedent to reuse
elsewhere or later without asking again.
