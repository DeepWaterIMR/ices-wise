# AGENTS.md — ices-wise

ices-wise is part of [Fiskwise](https://deepwaterimr.github.io/fiskwise/). It teaches an agent to get public ICES stock data from R: assessment results and reference points (icesSAG), advice and advice history (ICES Advice and Scenarios Database), and official nominal catches (ICES catch statistics). Entry point for every agent; Claude Code imports this file from `CLAUDE.md`.

## Rules

1. **Read only.** Never call functions that write to ICES (`icesSAG::uploadStock`, `setSAGSettingForAStock`, `sag_use_token`, ASD uploads), even if the user has a token.
2. **Name the source** of every number: SAG assessment estimate, ASD advice, or official nominal catch. They differ; never mix them silently.
3. **Provenance.** Save pulled tables to the project's `data/source/` and record stock code, `AssessmentKey`, `SAGStamp`, `adviceKey`, DOI, file edition and download date.
4. **Say when ICES has no data** and why (JRN-AFWG stocks after 2021, unpublished assessments, old stock codes), instead of reporting "no data".
5. Use wise-writing's `r-code-style` and `r-package-setup` for R code. Install packages only with the user's consent (Fiskwise saved consent in managed mode).
6. This repository holds instructions only. Never commit downloaded data.

## Capability router

| If the user wants to | Read |
|---|---|
| ICES assessment time series, reference points, stock status | `skills/ices-stock-data/SKILL.md` |
| Advised catch, advice basis, advice history, catch scenarios | `skills/ices-stock-data/SKILL.md` |
| Official catches by country and area, other nations' catches, historical landings | `skills/ices-catches/SKILL.md` |
| Install or update ices-wise | `skills/ices-install/SKILL.md`, `skills/ices-update/SKILL.md` |

## Working with other packs

- BAIT `catch-data` gives Norwegian landings by gear and vessel; ices-wise gives all countries' official totals.
- spict-wise and gadget-wise read the catch files described in `ices-catches`.
- wise-writing `academic-advice-sheet` and spict-wise `spict-advice-sheet` take the advice history and reference points from `ices-stock-data`.

## Knowledge

`knowledge/sag-services.md` · `asd-api.md` · `catch-statistics.md` · `stock-codes.md`
