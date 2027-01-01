# Agent instructions

This repository (`zen`, a play on *zoldt* + *den*) is Trent's Nix
configuration, built on [Den](https://github.com/denful/den)
([docs](https://den.denful.dev)). See [README.md](README.md) for the repo map
and related repositories.

## Scope and boundaries

`zen` is the public root composition flake where everything runs. It owns
host configurations, users, home configurations, whole-system variables, and
the thin glue aspects that connect those hosts and variables into the domain
flakes below using Den's constructs (namespaces, aspects, attributes/pipes, and
policies).

The domain flakes below act as flake inputs to `zen` and hold stable logic
that rarely changes; keep domain logic there rather than in `zen`. Spoke
flakes never import `zen`, keeping the dependency graph strictly one-way:

- **[zoldt/infra.nix](https://github.com/zoldt/infra.nix)** *(private)* —
  Terraform / OpenTofu infrastructure managed through
  [terranix](https://terranix.org), consumed lazily as a flake input and run
  from `zen` (wiring host data and whole-system variables via Den constructs
  such as custom classes, `den.schema.conf`, `den.attributes`, and
  `policy.instantiate`).
- **[zoldt/clusters.nix](https://github.com/zoldt/clusters.nix)** *(private)* — Kubernetes
  cluster aspects: `clusters.main` (bare-metal main `k3s` + initial bootstrap),
  `clusters.main-vm` (`clusters.main` wrapped inside a MicroVM guest), and
  `clusters.vps` (VPS `k3s` + initial bootstrap), plus `clusters.schema.host`
  and the built manifests under `manifests/` deployed by Argo. Consumed lazily
  as a flake input so a host in `zen` includes the aspect it needs.
- **[zoldt/agents.nix](https://github.com/zoldt/agents.nix)** — Greenfield Den
  flake exposing the `agents` namespace (`flake.denful.agents.*`) instead of
  reusing Home Manager's `programs.*` for MCP, skills, rules, or harnesses,
  plus standalone runnable wrapped agent packages
  (`nix run github:zoldt/agents.nix#<agent>`), AI tool packages, and
  `overlays.default`. Starts with `omp` (`agents.omp` + `packages.<system>.omp`);
  future harnesses like `agents.claude-code` follow the same pattern. If a new
  agent harness or AI tool needs to be packaged, it goes in `agents.nix` (not
  `packages.nix` or `zen`). Keep mutable auth/session state in `$HOME`.
- **[zoldt/nvim.nix](https://github.com/zoldt/nvim.nix)** — Standalone Neovim
  configuration built with [nvf](https://github.com/NotAShelf/nvf) and Den
  (following Den's `nvf-standalone` pattern) so `nix run github:zoldt/nvim.nix`
  works anywhere, and also consumed as a flake input by `zen`. Do not manage
  Neovim or agent configs via `git-sync` or a mutable dotfiles repo.
- **[zoldt/packages.nix](https://github.com/zoldt/packages.nix)** — Greenfield
  Den flake for all other custom packages (non-AI/non-harness) and reusable
  custom NixOS / Home Manager aspects and options not in nixpkgs. Exports
  `overlays.default`, `packages.*`, and `flake.denful.packages.*`. Put new
  non-AI packages and reusable options there, not here.
- **[zoldt/secrets.nix](https://github.com/zoldt/secrets.nix)** *(private)* —
  Standalone private secrets repository holding `secrets.schema.conf` (entity
  unlock options), `secrets.sops` (encapsulated `sops-nix` wiring so `zen`
  never touches `sops-nix` internals), the encrypted `sops` files, and a
  standalone `nix run github:zoldt/secrets.nix#edit -- [file.yaml]` workflow
  that edits via `sops` in a tempfile and auto-commits, pushes a branch, and
  opens a PR. Consumed lazily as a flake input; never commit `sops` files or
  plaintext credentials to `zen`.
- **[zoldt/.github](https://github.com/zoldt/.github)** — Reusable GitHub
  Actions workflows authored with
  [actions.nix](https://github.com/nialov/actions.nix) (`on.workflow_call`),
  pinned by commit SHA and called across all `zoldt/*` repos.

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
  options. Format with `nix fmt` (`alejandra`).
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
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `denful/den` (https://deepwiki.com/denful/den)
- **Official docs**: https://den.denful.dev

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
  and composing via `includes` and `provides` (alias `_`).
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
  explicitly with `_` so `import-tree` skips them.
- **Module layout**: Keep repo-wide flake and Den wiring flat in `modules/`;
  put all actual implementation details (hosts, users, homes, settings,
  packages, dev shells, and aspects) in the domain directory that applies:

  ```text
  modules/
    dendritic.nix   # flake-file + den bootstrap, core inputs, and perSystem.formatter (alejandra)
    defaults.nix    # den.default, den.schema.conf (shared vars), den.schema.* defaults
    diagrams.nix    # pure flake.diagrams via den-diagram
    dev-shells/     # reusable devShells (e.g. nix.nix: devShells.nix / default with nixd + alejandra)
    hosts/          # one file (or dir with hardware) per host: den.hosts.<sys>.<host> + den.aspects.<host>
    users/          # one file per user: den.users.<user> (with hosts), den.aspects.<user>, and standalone den.homes
    desktop/        # Noctalia, Hyprland, GUI apps, browsers, theming
    shell/          # fish, starship, direnv, CLI utilities
    terminal/       # terminal emulator, multiplexer, TUI tools
    dev/            # language toolchains, git, nvim.nix integration
    system/         # admin.nix (nh + fleet-admin tools), disks, preservation, hardware, audio, nix, comin, tailnet, base host secrets.nix glue
    services/       # host services and thin namespace wiring from domain flakes (clusters, agents, infra)
  ```

  No separate `modules/hosts.nix`, `modules/vars.nix`, `modules/dev-shell.nix`,
  or `modules/nh.nix`: hosts declare themselves in `modules/hosts/`, users
  claim hosts via `den.users.<user>.hosts` (and co-locate their standalone
  `den.homes` unless there is a reason not to) in `modules/users/`, shared
  scalar vars live in `modules/defaults.nix`, reusable dev shells live in
  `modules/dev-shells/`, and `nh` lives in `modules/system/admin.nix` (imported
  on machines where Trent administers the fleet).
- **Declarative `flake.nix` (`flake-file`)**: Declare inputs in modules under
  `flake-file.inputs` and regenerate `flake.nix` with `nix run .#write-flake`.
  Never edit `flake.nix` by hand.
- **Flake output placement**:
  - Use **`flake.*`** (no `perSystem`) for pure, system-independent outputs
    such as `flake.diagrams`.
  - Use **`perSystem`** for simple repo-local/reusable utilities
    (`devShells.nix` / `devShells.default` under `modules/dev-shells/`,
    `formatter = pkgs.alejandra`, VM runners). Expose runnable scripts as
    `packages.<name>` directly rather than adding redundant `apps.<name>`
    wrappers. (`nh` lives in the `admin` aspect in `modules/system/admin.nix`,
    not as a flake-level utility.)
  - Use **Den aspect output classes** (`den.aspects.<feature>.packages` /
    `.devShells`) only when individual feature aspects need to contribute
    packages or dev tools dynamically.
- **Consuming spoke flakes**:
  - Spoke flakes publish Den namespaces (`flake.denful.<ns>`) rather than
    vanilla `homeManagerModules.default` / `nixosModules.default` + `.enable`
    booleans. Inclusion activates an aspect (`includes = [ agents.omp ]`);
    namespace merging lets `zen` extend imported aspects directly. Standalone
    non-Den use goes through `packages.<system>.*`.
  - Wire each spoke into `zen` via `flake-file.inputs` using Den's namespace
    pattern:

    ```nix
    imports = [ (inputs.den.namespace "agents" [ inputs.agents ]) ];
    den.schema.conf.imports = [ secrets.schema.conf ]; # when a spoke exports schema modules
    den.aspects.trent.includes = [ agents.omp ];
    den.aspects.my-host.includes = [ clusters.main secrets.sops ];
    ```

    Namespace-level `classes` (`<ns>.classes.*`) merge automatically into
    `den.classes` on import; namespace-level `schema` (`<ns>.schema.*`) must be
    imported explicitly into `den.schema.*`. Never expect `__functor` or
    non-context named-arg factory functions from `flake.denful.<ns>` (`namespace.nix`
    strips `__functor` on import).
  - **Empty-attrset stubbing**: During initial scaffolding, spoke flakes export
    every planned aspect and schema module as `{ }` (and `overlays.default` as
    `_final: _prev: { }`) so `zen` can wire namespaces, schema imports, and
    `includes` from day one without defensive shims.
  - With `home-manager.useGlobalPkgs = true`, apply `overlays.default` on
    `nixos` only (shared automatically with Home Manager — do not duplicate
    `nixpkgs.overlays` inside `homeManager`).
  - Keep `agents.nix`'s `llm-agents` `nixpkgs` unfollowed (do not force
    `inputs.nixpkgs.follows = "nixpkgs"` on `agents.nix`) so packages hit the
    numtide binary cache.
  - Keep private inputs (`infra.nix`, `clusters.nix`, `secrets.nix`) lazy
    (referenced only inside host/service/stack option bodies, never forced at
    top level) so public outputs like `devShells.nix` stay consumable without
    private-repo credentials.
  - Never add `zen` as a flake input to any spoke repo (keep the flake
    dependency graph acyclic).
- **No defensive shims or domain-service secrets in `zen`**: Service-specific
  `sops.secrets` declarations (such as `paseo-api-token` for `agents.nix`)
  and reusable domain aspects (`clusters`, `agents`, `infra`, `packages`)
  belong in the owning domain flake, not wrapped inside `zen`. If a domain
  flake does not yet export what `zen` needs, export it from that domain
  flake (or track the dependency) rather than writing defensive
  `lib.optional` existence-check shims in `zen`.
- **Den & NixOS gotchas**:
  - Use `stateVersion = "26.11"` (via `den.default`).
  - Keep `"user"` in `den.schema.user.classes` (`[ "user" "homeManager" ]`) so
    enabling Home Manager does not drop the `user` class.
  - Host-included aspects deliver Home Manager config via
    `provides.to-users.homeManager`, never top-level `homeManager`.
  - Keep `imports = [ ... ];` at the top level of a NixOS module, never inside
    `lib.mkMerge`.
  - `zen` never imports `sops-nix` directly and never sets `sops.*` options.
    Import `secrets.schema.conf` into `den.schema.conf.imports`, set per-entity
    `secrets.*` unlock fields (`ageKeyFile`, `sshKeyPaths`, `sshKeyFile`,
    `sshKeyCommand`, `ageKeyCommand`) on hosts/users/homes, and include
    `secrets.sops`. Raw age keys (`SOPS_AGE_KEY`) never enter Nix expressions
    (runtime env only). Service-specific `sops.secrets.<name>` declarations
    stay in their owning spoke flake, gated safely on `options ? sops`.

## Code intelligence and config graph

- **Repo dev shell & Nix LSP (`nixd`)**: Defined in `modules/dev-shells/nix.nix`
  (`perSystem.devShells.nix`, aliased to `devShells.default` for `nix develop`
  inside `zen` — not installed system-wide on hosts, and without `nh`, which
  lives in `modules/system/admin.nix`). Provides `nixd` and `alejandra` for
  semantic Nix diagnostics, hover types, and flake/NixOS/Home Manager option
  resolution, and can be reused in other projects via
  `nix develop github:zoldt/zen#nix` or `inputsFrom`.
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
