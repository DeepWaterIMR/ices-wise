---
name: ices-update
description: Update ices-wise with git pull and re-sync the ices-* skills. Use when the user says "update ices-wise" or asks for newer ICES data recipes.
license: MIT
---

<!-- pack-resources:start -->
**Pack resources:** the `ices-wise` root is `~/.ices-wise/config.json` → `ices_wise_path`, else `~/.fiskwise/config.json` →
`components.ices-wise.path`, else the checkout containing this skill. Paths such as `knowledge/`
are relative to that root, never `../../` from a skills folder. Use absolute paths.
<!-- pack-resources:end -->

# Update ices-wise

If `fiskwise-update` invoked this skill, do only steps 2–5; it handles R packages.

1. Read `ices_wise_path` from `~/.ices-wise/config.json` (or `components.ices-wise.path` in `~/.fiskwise/config.json`).
2. `git -C <path> status --porcelain`. If there are local changes, report them and stop; never discard them.
3. `git -C <path> pull --ff-only`. If it is not a fast-forward, report it and stop.
4. Re-link or re-copy `skills/ices-*` as in `ices-install` Step 2. Remove registrations of `ices-*` skills that no longer exist, but only those that point into this pack.
5. Run `Rscript <path>/tests/smoke.R`.
6. Standalone only: if the user agrees, update `icesSAG` from CRAN (`install.packages("icesSAG")`).
7. Report the old and new `VERSION`, `git log --oneline <old>..HEAD`, and the smoke-test result.
