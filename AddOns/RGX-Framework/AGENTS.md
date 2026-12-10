# AGENTS.md — RGX-Framework

One shared WoW addon framework. Runtime is Lua 5.1-era WoW Lua. Developer
tooling is Node.js. The framework is not a player-facing addon; it loads
silently and exposes an API to dependent addons.

This file is the project entry point for every agent. It is written for two
audiences:

- **Installed-addon agents** helping a user with an RGX-based addon.
- **Source-tree agents** maintaining, testing, or releasing the framework.

## The One Rule

**Use the public contract. Extend the existing rails. Make the bug
unrepresentable.**

Do not reach into internals, rebuild WoW plumbing beside the framework, or
invent a second API for a problem the framework already owns.

## Source-Tree Agents: Read This First

If you have the full repository, read
[`docs/MAINTAINER-CONTRACT.md`](docs/MAINTAINER-CONTRACT.md) before changing
code, contracts, CI, references, or release tooling. It contains the
maintainer-only operating contract, Working Rules, ownership rails, build loop,
and escalation rules. It is not shipped in the player package or the public
mirror.

Also read every scoped `AGENTS.md` in the subtree you are editing.

### Required WoW Skill And Evidence Workflow

The canonical packs live in `skills/`: one self-contained directory per area with a
`SKILL.md`, `references/`, and any optional helpers. [`skills/README.md`](skills/README.md)
owns the inventory, module mapping, and coverage gaps. Every pack is agent- and
harness-neutral plain Markdown; no particular skill installer or integration is required.

Before addon design, client detection, compatibility changes, or WoW API lookups:

1. Use `wow-client-targets` to resolve the exact client/build and source route.
2. Use `wow-api-index` to resolve the symbol or event and its owning domain.
3. Use the relevant domain pack, such as `wow-api-events`, `wow-api-framexml`, or
   `wow-api-items-inventory`. Use `wow-addon-development` for architecture/porting and
   `wow-addon-structure` for TOC/load-order work.
4. If a needed pack is listed as a coverage gap, say so and use the index plus the primary
   references below. Never invent or assume an unshipped pack.

When the host advertises these IDs through its skill mechanism, load them by ID. Otherwise
read the same `SKILL.md` and referenced files directly from a matching Framework source
checkout. `skills/` is deliberately excluded from the player package and public mirror;
its absence there does not excuse skipping the workflow or citing from memory.

Authority order: the framework contract and tools (`contract/`, `tools/rgx-mcp`) first, then
`docs/MAINTAINER-CONTRACT.md`, then these skills. A skill is guidance, not evidence. Record
flavor, client build, upstream commit, file and line for every WoW API claim. Say so when an
answer comes from memory.

Delegate bulk reading and review to a cheaper model where the host allows it, and have a
stronger reviewer check milestones before you call work done. Mark any check you could not
run as not run.

## Installed-Addon Agents: Start Here

The installed addon contains the runtime and this file only. It does not
contain `docs/`, `tools/`, `tests/`, `.reference/`, graphs, or maintainer
instructions.

1. Read the public API documentation for the installed framework version.
   Obtain the matching source/docs from the project repository or release page.
2. Use documented public methods and modules. Do not reach into underscore
   fields, private tables, or loader internals.
3. Follow the required skill workflow above. Load the advertised skill IDs when
   available, or read the same packs as plain Markdown from the matching
   Framework source checkout; do not treat harness installation as mandatory.
4. Obtain WoW reference data yourself when you need to verify a Blizzard API:
   - [Ketho/BlizzardInterfaceResources](https://github.com/Ketho/BlizzardInterfaceResources)
   - [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source)
5. Record the client build, upstream ref, and commit. Confirm dump-derived
   conclusions against the shipped UI source. Never invent an API or assume a
   reference cache is current.

## Project Shape

```text
core/        runtime kernel: registry, events, timers, DB, compat, lifecycle
libraries/   reusable framework libraries (UI, fonts, media, timers, ...)
modules/     WoW-domain adapters (auras, combat, quest, housing, ...)
media/       framework branding assets only
contract/    schema, engines, vectors, API catalog
tools/       source-only CI, MCP, reference, release, and wiki tooling
tests/       source-only diagnostic fixtures
docs/        canonical documentation and history
```

`RGX-Framework.xml` is the runtime load order. `RGX-Framework.toc` owns version,
Interface values, and SavedVariables. A file under `libraries/` or `modules/`
is not active unless the XML manifest loads it.

## Runtime Architecture

One framework instance, shared by every RGX addon:

```lua
local addonName, RGX = ...
_G.RGXFramework = RGX
```

Consumers declare:

```toc
## RequiredDeps: RGX-Framework
```

Modules register through the framework:

```lua
RGX:RegisterModule("example", Example, {
    category = "library", -- or "game"
    global = "RGXExample",
})
```

Never add a third-party library loader, embed RGX inside consumers, or add an
external library as a framework runtime dependency.

## Consumer API

Preferred front door:

```lua
local addon = RGXAddon("MyAddon", {
    db = { enabled = true },
    slash = "myaddon",
})
```

`db` is stored in a SavedVariables table named after the addon (`MyAddonDB`, non-identifier characters removed;
`dbName = "..."` picks another name). The addon's TOC must declare it, or every setting resets on reload:

```toc
## SavedVariables: MyAddonDB
```

`local RGX = assert(_G.RGXFramework, ...)` is the advanced escape hatch, not the
normal authoring path.

Declarative rule: **bare forms assume; advanced forms unlock.** Do not create a
second simple API beside an advanced one. Extend the same key additively.

## Framework-First Rules

Use the framework's existing modules before writing new plumbing:

```lua
-- CORRECT
addon:RegisterEvent("PLAYER_LOGIN", handler)
addon:RegisterUnitEvent("UNIT_AURA", "player", handler)
addon:After(1, callback)
RGX:RegisterSlashCommand("foo", handler, "MYADDON")
RGX:SafeShow(frame)

-- WRONG in normal consumer/module code
local f = CreateFrame("Frame")
f:SetScript("OnEvent", handler)
C_Timer.After(1, callback)
SLASH_FOO1 = "/foo"
```

Also wrong: raw aura event/API plumbing, raw hook reassignment, unguarded
`SetAttribute`, and replacing framework mixins/modules with local copies.

All shared callback dispatch must stay failure-isolated. One consumer callback
must not break unrelated consumers.

## WoW Safety

- Respect combat lockdown, protected frames/attributes, taint, secret/restricted
  values, addon load order, and SavedVariables lifecycle.
- A caught Lua error does not undo taint. `pcall` is not taint safety.
- Verify APIs against the client Interface you are targeting. Do not guess a
  Blizzard signature or infer it from a branch name.
- Prefer secure hooks and framework wrappers over replacing Blizzard functions.
- Verify protected and restricted paths in the real client; headless mocks
  cannot prove taint safety or rendered behavior.

## Reference Data and Freshness

Reference data is development-only and never a runtime or release dependency.

- Primary discovery reference: Ketho client-state dumps under
  `.reference/wow-api-dump/` (globals, events, enums, widget APIs, templates,
  mixins). Read `manifest.json` for the pinned branch, commit, and build.
- Confirmation layer: Gethe shipped UI source under `.reference/wow-ui-source/`
  (generated API docs, FrameXML, SharedXML). Record `version.txt`, the upstream
  ref, and the commit for each cited flavor.
- Record client build, upstream ref, and commit for every cited fact.
- In a source checkout, run `node tools/reference/check-freshness.mjs` before
  compatibility changes. If stale, sync the references and rebuild the graph.
- Reference caches, manifests, graphs, and gap reports are source-only. Never
  package them or mirror them publicly.
- Ecosystem prior art: AddonLearner (`rgxmods/warcraft/AddonLearner` on GitLab) mines
  popular addons for compatibility, flavor-gating, timer, event, secure-frame, TOC and locale
  patterns. Read it there before changing those areas: curated `docs/findings/` and
  `docs/candidates/`, machine baselines in `docs/learned/`. Its knowledge is never copied
  into this repo. Treat a matching upstream pattern as prior art to verify against the
  contract and reference data, not as evidence. Cite it as `<addon>@<sha> file:line`, and never
  copy upstream addon code. File prior art that invalidates an assumption in the owning
  project's tracker with the finding linked.

## Validation

Run the checks that match the change. From the repository root:

```bash
npm --prefix tools/ci ci
npm --prefix tools/ci run lua-check
npm --prefix tools/ci run lua-runtime-check
npm --prefix tools/ci run schema-check
npm --prefix tools/ci run flavor-check
npm --prefix tools/ci run package-check
npm --prefix tools/ci run docs-check
npm --prefix tools/ci run arch-check
```

Additional gates:

- Schema, declarative runtime, generator, validator, audit, or contract changes:
  run `contract-bundle-check` and the RGX-Hello MCP end-to-end test.
- Packaging or release changes: verify the runtime archive inventory, exclusions,
  flavor TOCs, release metadata, and public-mirror tree.
- Documentation-only changes: verify referenced files and commands, run
  `docs-check`, and inspect the diff. Do not fabricate runtime results.

Validation branches:

| Change | Required evidence |
|---|---|
| Docs/instructions | `docs-check`, link/path verification, diff check |
| Runtime/shared boundary | Lua syntax, full runtime harness, architecture, flavor, package |
| Declarative/schema/MCP | Runtime + schema + docs + contract bundle + RGX-Hello E2E |
| Database | Runtime harness plus reload persistence, migration, profile switching, visual restore |
| UI | Geometry, scroll, resize/show/hide, tab/page transitions, callback args, persisted visual state |
| Compatibility/safety | Flavor checks plus real-client combat/protected/taint/secret evidence |
| Packaging/release | Archive inventory, metadata, checksums, distribution verification |

A skipped, failed, or unavailable check is a blocker to that claim, not
permission to bypass it.

## Source Workflow

1. Inspect `git status`, branch, diff, remotes, stashes, and untracked files.
   Preserve concurrent work and never expose credentials.
2. Find the canonical GitLab issue/MR before changing scope. Search open and
   closed items; record acceptance criteria, dependencies, and manual gates.
3. Work on a task branch from the correct base. Make the smallest congruent
   change through existing owners and rails.
4. Update runtime, schema, docs, fixtures, and contract tooling together when
   the change crosses those layers.
5. Run the applicable gates at the exact candidate SHA. Inspect the final diff
   and `git diff --check`.
6. Commit/push only when requested. Use the canonical MR flow and attach
   evidence; do not claim unrun tests, live-client behavior, or deployment.
7. Leave the task open when required manual or external evidence remains.

GitLab is authoritative for development, issues, MRs, and CI. GitHub is the
downstream public distribution. Public GitHub tags are sanitized release trees;
their SHAs intentionally differ from the full-source GitLab tags.

**Workforce exclusion.** The Hermes workforce does not operate on this
repository. Operator directive 2026-10-27: no workforce role implements,
reviews, gates, merges, or releases here, and workforce roles are not
assigned to this repository. Any workforce session that arrives here must
report the exclusion to the operator and stop; all work and merges are
operator-owned. This keeps the shared validation pipeline, protected
release tags, Wago, and README preservation under direct operator
control.

## Package and Public Boundary

The player package contains runtime files plus `AGENTS.md`. It excludes:

- `docs/`, `contract/`, `tools/`, `tests/`, `skills/`
- `.reference/`, manifests, graphs, and reference caches
- internal CI, maintainer contracts, historical changelogs, and internal project docs
- consumer-specific names, internal issue links, and development-only material

The public mirror is generated from `tools/release/public-mirror.json`. Do not
copy internal-only files into the runtime package or add them to the public
allowlist without an explicit ownership and review decision.

## Completion Checklist

- Did I use the public API and existing framework owners?
- Did I keep the bug class unrepresentable rather than patching around it?
- Did I verify the Blizzard API and reference build/ref?
- Did I preserve taint, combat, protected-frame, secret-value, and flavor safety?
- Did I update runtime, schema/contract, docs, and tests together where needed?
- Did I run the applicable gates and inspect the final diff?
- Did I avoid claiming unrun tests, manual validation, or deployment?
- Did I keep internal references, consumer identities, and credentials out of
  the wrong surface?

Ask after every change:

> Did RGX become easier, safer, and more consistent to build with without
> becoming structurally worse to build on?
