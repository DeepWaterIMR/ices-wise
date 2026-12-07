# Contributing to ices-wise

- Keep skills short; put service details in `knowledge/` and link to them.
- Check every claim about an ICES service against the live service and say when it was checked. ICES services and file locations change; update `knowledge/` and `tests/smoke.R` together.
- Never commit downloaded data. `.gitignore` blocks data extensions as a safety net.
- R code follows wise-writing's `r-code-style` (tidyverse, native pipe, `pkg::fn` in recipes).
- Every commit bumps the patch version (`VERSION`) through `.githooks/pre-commit`; enable it with `git config core.hooksPath .githooks`. See the [Fiskwise version policy](https://github.com/DeepWaterIMR/fiskwise/blob/main/docs/VERSIONING.md).
- Run `Rscript tests/smoke.R` before committing.
