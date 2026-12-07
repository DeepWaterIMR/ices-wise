[![Part of the Fiskwise ecosystem](https://deepwaterimr.github.io/fiskwise/assets/part-of-fiskwise.svg)](https://deepwaterimr.github.io/fiskwise/)

# ices-wise — ICES stock data for AI coding agents

<!-- version -->
**Version 0.0.1** (2026-12-07)

ices-wise is a knowledge pack that teaches a coding agent (Claude Code, Codex, Cursor, Gemini CLI, …) to fetch public ICES stock information from R with tidyverse code:

1. **Assessment results** from the ICES [Stock Assessment Graphs](https://sg.ices.dk) database with [icesSAG](https://github.com/ices-tools-prod/icesSAG): recruitment, SSB, F, assessment catches, reference points and stock status (`ices-stock-data`).
2. **Advice** from the ICES Advice and Scenarios Database: advised catch, basis, period, DOI, advice history and catch-scenario tables (`ices-stock-data`).
3. **Official nominal catches** by species, country and ICES area from the ICES [catch statistics](https://www.ices.dk/data/dataset-collections/Pages/Fish-catch-and-stock-assessment.aspx), shaped for spict-wise and gadget-wise (`ices-catches`).

It documents the traps: hierarchical catch areas that double count, confidential `0 c` values, assessment versus official catches, old stock codes before 2017, and the Northeast Arctic stocks that left ICES for the Joint Russian–Norwegian Arctic Fisheries Working Group after 2021.

## Install

```text
install https://github.com/DeepWaterIMR/ices-wise
```

or, with [Fiskwise](https://deepwaterimr.github.io/fiskwise/), ask for ICES data and the agent offers to install it. Needs R with `icesSAG` and `jsonlite` (CRAN) and internet access to ICES. No credentials, database or intranet.

## Skills

| Skill | Use for |
|---|---|
| `ices-stock-data` | ICES assessment results, reference points, stock status, advice and advice history |
| `ices-catches` | ICES official nominal catches and historical landings |
| `ices-install`, `ices-update` | Lifecycle |

Reference notes are in [`knowledge/`](knowledge/). `tests/smoke.R` checks the live services.

## Data and citation

ICES data are public under the [ICES data policy](https://www.ices.dk/data/guidelines-and-policy/Pages/ICES-data-policy.aspx). Cite ICES advice by its DOI and assessment results by the expert-group report; cite the catch statistics as ICES (year of the edition), *Official Nominal Catches 2006–<last year>*. Cite icesSAG with `citation("icesSAG")`. ices-wise contains instructions only, never data.

## Use of generative AI

Much of the documentation and code in this repository was written with an AI coding assistant (Claude Opus 5.5, Anthropic) from the maintainer's instructions. The maintainer reviewed, tested and accepted all AI-generated material and is responsible for it. Commits made with AI assistance carry a `Co-Authored-By` line in the Git history. This follows the rOpenSci policy on generative AI in software review.

## License

MIT. icesSAG and the ICES data have their own licences.
