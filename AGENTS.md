# Agent instructions

This repository (`zen`, a play on *zoldt* + *den*) is Trent's Nix
configuration, built on [Den](https://github.com/denful/den)
([docs](https://den.denful.dev)). See [README.md](README.md) for the repo map
and related repositories.

## Scope and boundaries

`zen` is the root composition flake where everything runs. It owns host
configurations, users, home configurations, whole-system variables, and the
thin glue aspects that connect those hosts and variables into the upstream
flakes using Den's constructs (namespaces, aspects, attributes/pipes, and
policies).

The domain flakes below act as flake inputs to `zen` and hold stable logic
that rarely changes; keep domain logic there rather than in `zen`:

- **`zoldt/infra.nix`** *(planned, from scratch)* — Terraform / OpenTofu
  infrastructure managed through [terranix](https://terranix.org), consumed as
  a flake input and run from `zen` (wiring host data and whole-system
  variables via Den constructs such as custom classes, `den.attributes`, and
  `policy.instantiate`).
- **[zoldt/clusters.nix](https://github.com/zoldt/clusters.nix)** — Kubernetes
  cluster modules, including `k3s` and its initial configuration, a MicroVM
  configuration that wraps the bare-metal cluster config, and the built
  manifests that Argo deploys. Consumed as a flake input so a host in `zen`
  can include either the bare-metal module or the MicroVM-wrapped module to
  support both bare-metal and virtualized clusters.
- **[zoldt/agents.nix](https://github.com/zoldt/agents.nix)** — AI agent
  harnesses, AI tools, standalone runnable agent packages
  (`nix run github:zoldt/agents.nix#<agent>` so agents can run anywhere), and
  server-side agent services. If a new agent harness or AI tool needs to be
  packaged, it goes in `agents.nix` (not `packages.nix` or `zen`). Consumed as
  a flake input; currently exports overlays plus `modules.homeManager` and
  `modules.nixos` (to be refactored to standalone runnable wrappers and Den
  aspects, keeping mutable auth/session state in `$HOME`). Consume those from
  `zen` rather than duplicating them here.
- **`zoldt/nvim.nix`** *(planned, standalone `nvf`)* — Standalone Neovim
  configuration built with [nvf](https://github.com/NotAShelf/nvf) (following
  Den's `nvf-standalone` pattern) so `nix run github:zoldt/nvim.nix` works
  anywhere, and also consumed as a flake input by `zen`. Do not manage Neovim
  or agent configs via `git-sync` or a mutable dotfiles repo.
- **[zoldt/packages.nix](https://github.com/zoldt/packages.nix)** — All other
  custom packages (non-AI/non-harness) and custom NixOS / Home Manager modules
  and options not in nixpkgs. Consumed as a flake input; currently exports
  `overlays.default`, `homeModules`, and `nixosModules` (eventually to be
  refactored to Den aspects). Put new non-AI packages and reusable module
  options there, not here.
- **Secrets (external secrets repo, TBD)** — Secrets do not go in `zen`; they
  belong in the external secrets repository (including `sops-nix` secrets,
  exact repo TBD). Never commit `sops` files or plaintext credentials to `zen`.

## Core principles

- **One way to do each thing.** Follow the conventions in this file even if
  nearby code doesn't. When the owner changes a rule, update `AGENTS.md` in the
  same change. Ask before introducing a new recurring convention.
- **Use what's already solved.** Prefer nixpkgs packages, upstream NixOS / Home
  Manager options, Den batteries (`den.batteries.*`), and proven flakes over
  custom code. When nothing proven fits, explain what you checked before
  writing custom code.
- **Code is the docs.** Don't restate what configuration does in prose. Put
  *why* in comments beside the code. Keep `README.md` as a directory/command
  map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, aspects, and
  options. Format with `nix fmt`.

## Den conventions

This flake starts from Den's `default` template (`flake-parts`, `flake-file`,
`import-tree`, `home-manager`, `nh`).

### Look up current Den docs first

Den evolves quickly (for example, `den.quirks` was renamed to
`den.attributes`). Do not guess Den APIs from memory — check live docs via the
repo's MCP servers (`.mcp.json`) or upstream docs:

- **Context7 MCP** (`https://mcp.context7.com/mcp`):
  - `/denful/den` — Den framework, aspects, policies, batteries, capture
  - `/denful/import-tree` — module tree auto-discovery
  - `/denful/flake-file` — declarative `flake.nix` generation
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `denful/den` (https://deepwiki.com/denful/den)
- **Official docs**: https://den.denful.dev

### Mental model

Keep Den's four concepts distinct:

- **Entities** (`den.hosts`, `den.homes`, and hosted `users`): *what exists*
  and its per-entity data. Put shared entity options and defaults in
  `den.schema.<kind>`.
- **Aspects** (`den.aspects.<feature>`): *what a feature does*, keeping its
  class modules (`nixos`, `darwin`, `homeManager`, etc.) together in one place
  and composing via `includes` and `provides` (alias `_`).
- **Policies** (`den.policies`): *how entities relate* and where content routes.
  Prefer Den's built-in policies and `den.batteries.*` (`define-user`,
  `primary-user`, `mutual-provider`, `unfree`, etc.) over custom policies.
- **Attributes & pipes** (`den.attributes`): structured data shared across
  aspects without coupling them directly.

### Files and flake wiring

- **Auto-discovery (`import-tree`)**: Every `.nix` file under `modules/` is
  imported automatically. Prefix helper files or directories that are imported
  explicitly with `_` so `import-tree` skips them.
- **Declarative `flake.nix` (`flake-file`)**: Declare inputs in modules under
  `flake-file.inputs` and regenerate `flake.nix` with `nix run .#write-flake`.
  Never edit `flake.nix` by hand.
- **Composing domain flakes**: Pull `infra.nix`, `clusters.nix`, `agents.nix`,
  `nvim.nix`, and `packages.nix` in as `flake-file.inputs` and run everything
  from `zen`. Keep reusable domain logic in those flakes; keep `zen` to
  host/user/home declarations, whole-system variables (`den.attributes`), and
  the glue aspects/namespaces (`inputs.den.namespace`) that plug them
  together.
- **Interim consumption of `agents.nix` and `packages.nix`**: Apply their
  overlays (`overlays.default`) and import their exported Home Manager / NixOS
  modules inside the appropriate Den aspect class block (`homeManager` /
  `nixos`) until those repos are refactored into Den aspects.

## Code intelligence and config graph

- **Nix LSP (`nixd`)**: Planned for the repo `devShell` (`nix develop`) to
  provide semantic Nix diagnostics, hover types, and flake/NixOS/Home Manager
  option resolution for editors and LSP-capable harnesses.
- **Config graph (`den-diagram`)**: Planned as a flake app (`nix run .#graph`)
  built on `den.lib.capture` (`captureFleet`) and
  [denful/den-diagram](https://github.com/denful/den-diagram). Because
  `import-tree` and Den's aspect/policy pipeline resolve dynamically at Nix
  evaluation time, static file inspection cannot show the final wiring. Use
  `nix run .#graph` (once stubbed) before and after structural aspect, host, or
  policy changes to inspect:
  - scope topology (`scope-topology`)
  - which aspects reach each host/user and what constraints excluded them
  - policy resolution and cross-aspect pipe flows (`policy-resolution`,
    `pipe-flow`)

## Workflow and verification

- **Git tracking for Nix**: Flakes only see Git-tracked files. Stage new `.nix`
  files explicitly by name (`git add <file>`, avoiding blind `git add -A`)
  before evaluating, or use `path:$PWD` locally and still verify the Git-backed
  flake before pushing.
- **Checks (once stubbed)**:
  - Run `nix fmt` and `nix flake check` (including `check-flake-file`) before
    pushing.
  - For layout-only refactors, compare every affected host's
    `config.system.build.toplevel.drvPath` before and after; explain any
    difference with `nix-diff`.
  - Run `nix run .#graph` when changing aspects, includes, or policies to verify
    the resolved topology.
- **Landing changes**: Once the repo is initialized, land changes on `main` via
  pull requests on topic branches rather than pushing directly to `main`. Ask
  before switching a machine unless the owner requested it.
- **Shell**: Use non-interactive flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`) so commands never hang on prompts.
