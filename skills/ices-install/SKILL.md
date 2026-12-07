---
name: ices-install
description: Install or set up ices-wise for ICES stock data ("install ices-wise", "install https://github.com/DeepWaterIMR/ices-wise"), or when ICES assessment results, advice or official catches are requested and the pack is missing. Clones it, registers skills and checks icesSAG.
license: MIT
---

<!-- pack-resources:start -->
**Pack resources:** the `ices-wise` root is `~/.ices-wise/config.json` → `ices_wise_path`, else `~/.fiskwise/config.json` →
`components.ices-wise.path`, else the checkout containing this skill. Paths such as `knowledge/`
are relative to that root, never `../../` from a skills folder. Use absolute paths.
<!-- pack-resources:end -->

# Install ices-wise

ices-wise needs no database, credentials or intranet: only R with `icesSAG` and `jsonlite`, and internet access to ICES.

If `fiskwise-install` invoked this skill, handle only the checks in Step 4 and leave clone, registry, skill registration and dependency bookkeeping to it.

## Step 1 — Locate or clone

Reuse an installation recorded in `~/.ices-wise/config.json` (`ices_wise_path`) or `~/.fiskwise/config.json` (`components.ices-wise.path`). Otherwise clone beside the other packs (the parent of `academic_writing_path` in `~/.wise-writing/config.json` when wise-writing is installed), or another user-space location the user prefers. Never clone at a filesystem root or system directory. If the user already cloned it into the workspace, reuse that clone.

```bash
git clone https://github.com/DeepWaterIMR/ices-wise "<path>/ices-wise"
```

## Step 2 — Register the skills

Link each `skills/ices-*` folder individually into the agent's user-level skills folder: Claude Code `~/.claude/skills/`, Codex and other agents `~/.agents/skills/`. Leave a link that already resolves to the source in place. Move a differing entry at a destination to a timestamped backup before linking. Never touch unrelated skill entries. Use a copy when links are not possible.

## Step 3 — Record the install

```json
{ "ices_wise_path": "<path>/ices-wise", "installed_at": "<date>" }
```

Write it to `~/.ices-wise/config.json`. Enable the version hook for maintainers: `git -C <path> config core.hooksPath .githooks`, unless a custom hook path is already set.

## Step 4 — Check R packages

Check with `nzchar(system.file(package = "icesSAG"))` and the same for `jsonlite`, `readr`, `tidyr`, `dplyr`. In Fiskwise-managed mode, use its saved R-install consent and package helper; do not install twice. Standalone, install missing CRAN packages only with the user's authorization:

```r
install.packages(c("icesSAG", "jsonlite"))
```

Then run the smoke test (it needs internet and is skipped when ICES is unreachable):

```bash
Rscript "<path>/ices-wise/tests/smoke.R"
```

## Done

Tell the user ices-wise is installed, give the icesSAG version, and how to start: *"Get the latest ICES assessment and advice history for ghl.27.561214."*
