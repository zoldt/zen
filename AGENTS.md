# Agent instructions

This repository (`zen`, a play on *zoldt* + *den*) is Trent's Nix
configuration, built on [Den](https://github.com/denful/den)
([docs](https://den.denful.dev)). See [README.md](README.md) for the repo map
and related repositories.

## Scope and boundaries

`zen` is the public root composition flake where everything runs. It owns
host configurations, users, home configurations, whole-system variables,
non-GitHub Terraform / OpenTofu infrastructure-as-code managed through
[terranix](https://terranix.org) under `modules/infra/`, and the thin glue
aspects that connect those hosts and variables into the domain flakes below
using Den's constructs (namespaces, aspects, attributes/pipes, and policies).

The domain flakes below act as flake inputs to `zen` and hold stable logic
that rarely changes; keep domain logic there rather than in `zen`. Spoke
flakes never import `zen`, keeping the dependency graph strictly one-way:

- **[zoldt/clusters.nix](https://github.com/zoldt/clusters.nix)** *(private)* — Kubernetes
  cluster modules and thin Den aspects: dual-exports `nixosModules.{default,main,main-vm,vps}`
  (with backend-agnostic secret inputs like `token.file` — no `sops-nix`
  coupling) and `denful.clusters.{main,main-vm,vps,schema.host}` (`main-vm`
  wraps `main` inside a MicroVM guest), plus the built manifests under
  `manifests/` deployed by Argo. Consumed as a flake input so a host in `zen`
  includes the aspect or module it needs.
- **[zoldt/agents.nix](https://github.com/zoldt/agents.nix)** — Greenfield Den
  flake dual-exporting `homeModules.default` (top-level `agents.*` namespace
  never delegating to Home Manager's `programs.*`, keeping `rules`/`skills`/`mcp`
  independent of `omp`), `nixosModules.{default,overlay}` (server-side agent
  services with backend-agnostic secret inputs — no `sops-nix` coupling — plus
  overlay module), thin
  `denful.agents.{base,overlay,omp,rules,skills,mcp,paseo,schema.conf}`
  wrappers, standalone runnable wrapped agent packages
  (`nix run github:zoldt/agents.nix#<agent>`), AI tool packages, and
  `overlays.default`. Starts with `omp` (`agents.omp` + `packages.<system>.omp`);
  future harnesses like `agents.claude-code` follow the same pattern. If a new
  agent harness or AI tool needs to be packaged, it goes in `agents.nix` (not
  `packages.nix` or `zen`). Keep mutable auth/session state in `$HOME`.
- **[zoldt/dev.nix](https://github.com/zoldt/dev.nix)** — Public flake with
  zero `zoldt/*` inputs owning Trent's portable
  [nvf](https://github.com/NotAShelf/nvf) Neovim configuration (with LSPs,
  formatters, linters, and treesitter grammars bundled in its Nix wrapper
  closure — no Mason) and reusable project dev shells (`devShells.<system>.nix`
  / `default`) that bundle Neovim into every shell. Dual-exports
  `packages.<system>.default`, `devShells.<system>.{nix,default}`,
  `homeModules.default`, `nixosModules.default`, and
  `denful.dev.{nvim,schema.conf}`. Do not manage Neovim or agent configs via
  `git-sync` or a mutable dotfiles repo.
- **[zoldt/packages.nix](https://github.com/zoldt/packages.nix)** — Greenfield
  Den flake for all other custom packages (non-AI/non-harness) and reusable
  custom NixOS / Home Manager modules and aspects not in nixpkgs. Dual-exports
  `overlays.default`, `packages.*`, `nixosModules.{default,overlay}`,
  `homeModules.default`, and `flake.denful.packages.*` (backend-agnostic secret
  inputs when needed — no `sops-nix` coupling). Put new non-AI packages and
  reusable options there, not here.
- **[zoldt/secrets.nix](https://github.com/zoldt/secrets.nix)** *(private)* —
  Standalone private secrets repository and the **only** repo that touches
  `sops-nix`. Dual-exports `nixosModules.default` and `homeModules.default`
  (exposing `secrets.{enable,sopsFile,unlock.*,entries.<name>.path}`), thin
  `secrets.schema.conf` and `secrets.sops` Den wrappers, the encrypted `sops`
  files, and a standalone `nix run github:zoldt/secrets.nix#edit -- [file.yaml]`
  workflow that edits via `sops` in a tempfile and auto-commits, pushes a
  branch, and opens a PR. Never commit `sops` files or plaintext credentials to
  `zen`.
- **[zoldt/.github](https://github.com/zoldt/.github)** — Reusable GitHub
  Actions workflows authored with
  [actions.nix](https://github.com/nialov/actions.nix) (`on.workflow_call`),
  pinned by commit SHA and called across all `zoldt/*` repos, plus GitHub
  Terraform / OpenTofu (`terranix`, `github` provider) for `zoldt/*`
  repositories and settings.

## Core principles

- **One way to do each thing.** Follow the conventions in this file even if
  nearby code doesn't. When the owner changes a rule, update `AGENTS.md` in the
  same change. Ask before introducing a new recurring convention.
- **Research upstream APIs before writing code.** Before writing custom code,
  wrappers, or glue for any library, tool, flake, or framework (such as `den`,
  `den-diagram`, `flake-file`, `sops-nix`, or `nvf`), inspect its actual public
  API, top-level exports, helpers, and docs — do not stop at the first snippet
  that appears to work. Prefer nixpkgs packages, upstream NixOS / Home Manager
  options, Den batteries (`den.batteries.*`), and built-in library helpers over
  custom code. Do not write shell scripts or wrapper boilerplate when a pure
  flake output (`flake.*` + `nix eval --raw`) or direct runnable package
  (`packages.<name>`) already fits. When nothing upstream fits, briefly state
  what docs or exports you checked and why before writing custom code.
- **Documentation layers.** Universal rules live in Trent's global agent rules
  (moving into `zoldt/agents.nix`), with the short fallback summary above for
  unwrapped or remote sessions. `zen` owns the whole-fleet architecture and
  composition philosophy. Each spoke repo keeps a short, self-contained
  `AGENTS.md` covering only its own boundary, exported contract, layout, and
  checks — do not copy or sync prose across repos.
- **Code is the docs.** Don't restate what configuration does in prose. Put
  *why* in comments beside the code. Keep `README.md` as a directory/command
  map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, aspects, and
  options. Format with `nix fmt` (`pkgs.nixfmt-tree`, official RFC 166
  `nixfmt` with `[ whitespace ]` and `{ whitespace }`). `flake-file.formatter`
  uses its built-in default `pkgs: pkgs.nixfmt` — do not override it.
- **Scope and verification.** Treat docs-only requests as docs-only, keep
  rules with the component that owns them, and verify the requested outcome on
  the affected target before calling it fixed (reporting separately what was
  edited, checked, and activated).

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
  - `/terranix/terranix` — terranix module options and `flakeModule`
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `denful/den` (https://deepwiki.com/denful/den)
  - `terranix/terranix`
- **Official docs**: https://den.denful.dev and https://terranix.org

### Mental model

Keep Den's four concepts distinct:

- **Entities & shared scalar variables** (`den.hosts`, `den.users`, `den.homes`,
  and `den.schema.conf`): *what exists* and its per-entity data. Declare shared
  single-valued whole-system variables (like `base-url` or `tailnet`) as typed
  options on `den.schema.conf` inside `modules/defaults.nix` (inherited by every
  `host`, `user`, and `home` as scalar fields such as `host.base-url`), and
  per-kind defaults/options on `den.schema.<kind>`. Assign users to hosts from
  the user's side via `den.users.<user>.hosts` (host names,
  `den.lib.cond.always`, or conditions/predicates), and define a user's
  standalone `den.homes` alongside their user file in `modules/users/<user>.nix`
  unless a specific home doesn't fit there.
- **Aspects** (`den.aspects.<feature>`): *what a feature does*, keeping its
  class modules (`nixos`, `darwin`, `homeManager`, etc.) together in one place
  and composing via `includes` and direct nesting (reserving `provides` for
  cross-entity routing such as `provides.to-users.homeManager`).
- **Policies** (`den.policies`): *how entities relate* and where content routes.
  Prefer Den's built-in policies and `den.batteries.*` (`define-user`,
  `primary-user`, `mutual-provider`, `unfree`, etc.) over custom policies.
- **Attributes & pipes** (`den.attributes`): *multi-producer pools* (firewall
  ports, persisted paths, backup targets, cross-host pipe data) shared across
  aspects without coupling them directly — readers always receive a list, so do
  not use `den.attributes` for single-valued globals.

### Files and flake wiring

- **Auto-discovery (`import-tree`)**: Every `.nix` file under `modules/` is
  imported automatically. Prefix helper files or directories that are imported
  explicitly with `_` so `import-tree` skips them. Any module that only exists
  to provide a function for other modules must live in a `lib/` (auto-imported,
  exposing `flake.lib.*` / `den.lib.*`) or `_lib/` (skipped by `import-tree`,
  imported explicitly) directory, named `<function-name>.nix` in kebab-case
  matching the function it provides.
- **Module layout**: Keep repo-wide flake and Den wiring flat in `modules/`;
  put all actual implementation details (hosts, users, homes, settings,
  packages, dev shells, and aspects) in the domain directory that applies:

  ```text
  modules/
    dendritic.nix   # flake-file + den bootstrap, core inputs, and perSystem.formatter (nixfmt-tree)
    defaults.nix    # den.default, den.schema.conf (shared vars), den.schema.* defaults
    diagrams.nix    # pure flake.diagrams via den-diagram
    lib/ / _lib/    # function-only helpers named <function-name>.nix (kebab-case)
    dev-shells/     # repo devShells (nix.nix: inherits zoldt/dev.nix + opentofu, no nh)
    hosts/          # one file (or dir with hardware) per host: den.hosts.<sys>.<host> + den.aspects.<host>
    users/          # one file per user: den.users.<user> (with hosts), den.aspects.<user>, and standalone den.homes
    desktop/        # Noctalia, Hyprland, GUI apps, browsers, theming
    shell/          # fish, starship, direnv, CLI utilities
    terminal/       # terminal emulator, multiplexer, TUI tools
    dev/            # language toolchains, git, dev.nix integration
    system/         # admin.nix (nh + fleet-admin tools), disks, preservation, hardware, audio, nix, comin, tailnet, base host secrets.nix glue
    services/       # host services and thin namespace wiring from domain flakes (clusters, agents)
    infra/          # terranix / OpenTofu wiring, providers, and stacks (except GitHub, in zoldt/.github)
  ```

  No separate `modules/hosts.nix`, `modules/vars.nix`, `modules/dev-shell.nix`,
  or `modules/nh.nix`: hosts declare themselves in `modules/hosts/`, users
  claim hosts via `den.users.<user>.hosts` (and co-locate their standalone
  `den.homes` unless there is a reason not to) in `modules/users/`, shared
  scalar vars live in `modules/defaults.nix`, the repo dev shell lives in
  `modules/dev-shells/`, and `nh` lives in `modules/system/admin.nix` (imported
  on machines where Trent administers the fleet).
- **Standard `nixpkgs` URL & declarative `flake.nix` (`flake-file`)**: Set
  `flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";`
  (leaving `agents.nix`'s `llm-agents.nix` unfollowed) and use
  `github:denful/flake-file` (not the legacy `github:vic/flake-file` redirect).
  Bootstrap a fresh repo once with
  `nix flake init -t github:denful/flake-file#dendritic` (or a minimal
  bootstrap `flake.nix` refreshed with `nix run .#write-flake`); thereafter
  declare inputs under `flake-file.inputs` and regenerate `flake.nix` with
  `nix run .#write-flake`. Leave `flake-file.formatter` at its built-in default
  (`pkgs: pkgs.nixfmt`). Never edit `flake.nix` by hand.
- **Flake output placement**:
  - Use **`flake.*`** (no `perSystem`) for pure, system-independent outputs
    such as `flake.diagrams`.
  - Use **`perSystem`** for simple repo-local utilities
    (`devShells.nix` / `devShells.default` under `modules/dev-shells/`,
    `formatter = pkgs.nixfmt-tree`, VM runners). Expose runnable scripts as
    `packages.<name>` directly rather than adding redundant `apps.<name>`
    wrappers. (`nh` lives in the `admin` aspect in `modules/system/admin.nix`,
    not as a flake-level utility.)
  - Use **Den aspect output classes** (`den.aspects.<feature>.packages` /
    `.devShells`) only when individual feature aspects need to contribute
    packages or dev tools dynamically.
- **Terranix / OpenTofu (`modules/infra/`)**: Import
  `inputs.terranix.flakeModule` with `terraformWrapper.package = pkgs.opentofu`.
  Use `den.classes.terranix = { description = "..."; };` +
  `den.policies.host-to-terranix` (`den.lib.policy.instantiate`) for
  host-linked resources, and declare standalone non-host stacks (e.g.
  Cloudflare DNS) directly under
  `perSystem.terranix.terranixConfigurations.<stack>` in
  `modules/infra/<stack>.nix`. Set `terranix.exportDevShells = false` and
  `terranix.exportApps = false` (both default to `true` upstream) so `terranix`
  exports `packages.<system>.<stack>` (with `.plan`/`.apply`/`.destroy`
  passthru) cleanly without colliding with `devShells.default` or creating
  redundant `apps`. GitHub provider resources live in
  [zoldt/.github](https://github.com/zoldt/.github); all other Terraform /
  OpenTofu stacks live here. Add a `.gitignore` covering `config.tf.json`,
  `.terraform/`, `.terraform.lock.hcl`, `*.tfstate*`, and `*.tfplan`. Never
  commit `.tfstate`, `.terraform/`, or plaintext credentials; never run
  `tofu apply` or `tofu destroy` without explicit owner approval.
- **Consuming spoke flakes**:
  - Spoke flakes **dual-export** standard `homeModules` / `nixosModules` as
    the single source of truth (usable by any non-Den flake) plus thin
    `denful.<ns>.*` Den aspects wrapping them (inclusion activates an aspect).
    Standalone non-Den CLI use goes through `packages.<system>.*`.
  - Initialize [zoldt/dev.nix](https://github.com/zoldt/dev.nix) on `main`
    first so all spokes resolve `inputs.dev.devShells.${system}.nix`. Use
    `github:zoldt/<repo>` URLs for all spoke inputs (private repos authenticate
    via Nix `access-tokens` / `gh`).
  - Wire each spoke into `zen` via `flake-file.inputs` using Den's namespace
    pattern:

    ```nix
    imports = [
      (inputs.den.namespace "agents" [ inputs.agents ])
      (inputs.den.namespace "dev" [ inputs.dev ])
    ];
    den.schema.conf.imports = [ secrets.schema.conf ]; # when a spoke exports schema modules
    den.schema.host.includes = [ packages.overlay agents.overlay ];
    den.aspects.trent.includes = [ agents.rules agents.skills agents.mcp agents.omp dev.nvim ];
    den.aspects.my-host.includes = [ clusters.main secrets.sops ];
    ```

    Configure shared options (`agents.{rules,skills,mcp}`,
    `secrets.entries.<name>`, etc.) directly inside aspect `homeManager` /
    `nixos` modules. Because the reusable public `devShells.nix` lives in
    [zoldt/dev.nix](https://github.com/zoldt/dev.nix) (zero private inputs),
    `zen` can import the spoke namespaces directly at top level without
    breaking unauthenticated external `nix develop` usage.
    Namespace-level `classes` (`<ns>.classes.*`) merge automatically into
    `den.classes` on import; namespace-level `schema` (`<ns>.schema.*`) must be
    imported explicitly into `den.schema.*`. Never expect `__functor` or
    non-context named-arg factory functions from `flake.denful.<ns>` (`namespace.nix`
    strips `__functor` on import).
  - **Empty-attrset stubbing**: During initial scaffolding, spoke flakes export
    every planned standard module, aspect, and schema module as `{ }`
    (and `overlays.default` as `_final: _prev: { }`) so `zen` can wire
    namespaces, schema imports, and `includes = [ ... ]` from day one without
    defensive shims. Set typed spoke options (`agents.*`, `secrets.entries.*`,
    `clusters.*`) once the owning spoke declares its option schema.
  - With `home-manager.useGlobalPkgs = true`, apply `overlays.default` on
    `nixos` only (via `den.schema.host.includes = [ packages.overlay agents.overlay ]`;
    shared automatically with Home Manager — do not duplicate
    `nixpkgs.overlays` inside `homeManager`).
  - Keep `agents.nix`'s `llm-agents` `nixpkgs` unfollowed (do not force
    `inputs.nixpkgs.follows = "nixpkgs"` on `agents.nix`) so packages hit the
    numtide binary cache.
  - Never add `zen` as a flake input to any spoke repo (keep the flake
    dependency graph acyclic).
- **No defensive shims**: Reusable domain modules and aspects (`clusters`,
  `agents`, `packages`) belong in the owning domain flake, not wrapped inside
  `zen`. If a domain flake does not yet export what `zen` needs, export it from
  that domain flake (or track the dependency) rather than writing defensive
  `lib.optional` existence-check shims in `zen`.
- **Den & NixOS gotchas**:
  - Use `stateVersion = "26.11"` (via `den.default`).
  - Keep `"user"` in `den.schema.user.classes` (`[ "user" "homeManager" ]`) so
    enabling Home Manager does not drop the `user` class.
  - Always include a `description` string on any custom `den.classes.<name>`
    declaration (required by Den's `classSchemaType`).
  - Do not use deprecated `den.lib.parametric` / `fixedTo`; use plain
    parametric aspect functions (`{ host, ... }:` / `{ user, ... }:`).
  - Host-included aspects deliver Home Manager config via
    `provides.to-users.homeManager`, never top-level `homeManager`.
  - Keep `imports = [ ... ];` at the top level of a NixOS module, never inside
    `lib.mkMerge`.
  - **Decoupled secrets**: `zen` and spoke service repos (`agents.nix`,
    `clusters.nix`, `packages.nix`) never import `sops-nix` directly and never
    set raw `sops.*` options. `secrets.nix` is the sole owner of `sops-nix`:
    import `secrets.schema.conf` into `den.schema.conf.imports`, set per-entity
    activation unlock fields (`ageKeyFile`, `sshKeyPaths`, `sshKeyFile`,
    `sshKeyCommand`) — and `ageKeyCommand` on user entities for interactive CLI
    `SOPS_AGE_KEY_CMD` + `pkgs.sops` — include `secrets.sops`, declare
    `secrets.entries.<name>`, and wire `.path` into service modules' uniform
    `{ file; env; command; }` secret-source inputs (e.g.
    `agents.paseo.apiToken.file = config.secrets.entries.paseo-api-token.path;`).
    Raw age keys (`SOPS_AGE_KEY`) never enter Nix expressions (runtime env only).

## Code intelligence and config graph

- **Repo dev shell & Nix LSP (`nixd`)**: Defined in `modules/dev-shells/nix.nix`
  (`perSystem.devShells.nix`, aliased to `devShells.default` for `nix develop`
  inside `zen` — without `nh`, which lives in `modules/system/admin.nix`),
  inheriting `inputs.dev.devShells.${system}.nix` from
  [zoldt/dev.nix](https://github.com/zoldt/dev.nix) (`nvim`, `nixd`, `nixfmt`,
  `nixfmt-tree`) plus `pkgs.opentofu`. External or work projects reuse
  `nix develop github:zoldt/dev.nix#nix` (or `inputsFrom`) directly so they
  never need `zen`'s private inputs.
- **Config graph (`den-diagram`)**: Expose pure, system-independent
  `flake.diagrams` outputs built from `den.lib.capture.captureFleet` and
  [denful/den-diagram](https://github.com/denful/den-diagram) — no shell
  script wrapper needed. Because `import-tree` and Den's aspect/policy
  pipeline resolve dynamically at Nix evaluation time, inspect `flake.diagrams`
  before and after structural aspect, host, or policy changes using
  `den-diagram`'s built-in Markdown summaries (`diagram.text.fleetSummary`,
  `diagram.text.hostSummary`), Graph IR JSON (`diagram.fleetGraph.toJSON` /
  `diagram.toJSON`), and Mermaid views (`scope-topology`, `policy-resolution`,
  `pipe-flow`, per-host `aspects`):
  - `nix eval --raw .#diagrams.summary` — fleet-wide Markdown summary
  - `nix eval --raw .#diagrams.<host>-summary` — per-host aspects, classes,
    providers, policies, and pipes
  - `nix eval --raw .#diagrams.scope-topology` — Mermaid scope tree
  If writing rendered `.md`/`.svg` files to disk is ever needed, use
  `den-diagram`'s built-in `diagram.export.mkWriteScript` rather than a custom
  shell script.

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
  - Run `nix eval --raw .#diagrams.summary` (and `.#diagrams.<host>-summary`) when changing aspects, includes, or policies to verify the resolved topology.
  - Call reusable CI workflows from [zoldt/.github](https://github.com/zoldt/.github)
    pinned by commit SHA instead of duplicating workflow YAML across repos.
- **Landing changes**: Once the repo is initialized, land changes on `main` via
  pull requests on topic branches rather than pushing directly to `main`. Ask
  before switching a machine unless the owner requested it.
- **Shell**: Use non-interactive flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`) so commands never hang on prompts.
