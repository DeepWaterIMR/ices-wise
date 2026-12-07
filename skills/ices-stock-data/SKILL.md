---
name: ices-stock-data
description: ICES stock assessment results and advice with icesSAG and the ICES advice database (SSB, F, recruitment, assessment catches, reference points, stock status, advised catch, catch scenarios, advice history). Use for "get the ICES assessment for <stock>", reference points, advice history tables, or comparing with a published assessment.
license: MIT
---

<!-- pack-resources:start -->
**Pack resources:** the `ices-wise` root is `~/.ices-wise/config.json` → `ices_wise_path`, else `~/.fiskwise/config.json` →
`components.ices-wise.path`, else the checkout containing this skill. Paths such as `knowledge/`
are relative to that root, never `../../` from a skills folder. Use absolute paths.
<!-- pack-resources:end -->

# ICES stock assessment results and advice

Two public ICES web services, no login:

| Need | Source | Access |
|---|---|---|
| Assessment time series (recruitment, SSB, F, catches, landings, discards), reference points, stock status, expert group, areas | Stock Assessment Graphs (SAG) | `icesSAG` (CRAN) |
| Advised catch, basis, period, DOI, advice history since about 2017, catch-scenario table | Advice and Scenarios Database (ASD) | REST API via `jsonlite` (below) |
| Official nominal catches by country and area | ICES catch statistics | [`ices-catches`](../ices-catches/SKILL.md) |

SAG holds **no advice values**, only the advice DOI. Do not install `icesASD` (a 0.0.2 r-universe package with heavy dependencies); call its API directly.
Use wise-writing's `r-code-style` for the code and `r-package-setup` for loading. Details of every service and column: `knowledge/sag-services.md`, `knowledge/asd-api.md`, `knowledge/stock-codes.md`.

## 1. Find the assessment key

Everything is keyed by `AssessmentKey`. Use the exact stock code (`ghl.27.561214`, see `knowledge/stock-codes.md`); a bare `"cod"` matches every cod stock by label, description and species name.

```r
icesSAG::sag_messages(FALSE)
assessments <- icesSAG::findAssessmentKey("ghl.27.561214", year = 0, regex = FALSE, full = TRUE) |>
  tibble::as_tibble() |>
  dplyr::filter(Purpose == "Advice") |>
  dplyr::arrange(AssessmentYear)
key <- dplyr::last(assessments$AssessmentKey)
```

`year = 0` makes one request per year from 2015; give the years you need when you can. For the latest key of every stock, use `icesSAG::getLatestStockAdviceList()`. Only `Published` assessments are visible. Other `Purpose` values (`Bench`, `InitAdvice`) are benchmark and initial-advice runs: use them only when asked.

## 2. Get assessment results

```r
summary_tbl <- icesSAG::getSummaryTable(key) |> tibble::as_tibble()   # Year, recruitment, SSB, F (+ low/high), catches, landings, discards, units
refpts <- icesSAG::getFishStockReferencePoints(key) |> tibble::as_tibble()  # Blim, Bpa, FMSY, MSYBtrigger, Flim, Fpa, CustomRefPoint*
status <- icesSAG::getStockStatusValues(key) |> tibble::as_tibble()   # status table (stock size and fishing pressure by year)
full <- icesSAG::getStockDownloadData(key) |> tibble::as_tibble()     # all columns: OfficialLandings, ICES_Areas, SGName, Custom1..n
```

Several keys can be passed at once; `icesSAG::getSAG(stock, year, data = "summary" | "refpts" | "source-data")` wraps steps 1–2. Read units from `units`, `stockSizeUnits`, `stockSizeDescription` and `fishingPressureDescription`; they differ between stocks (tonnes, thousand tonnes, indices, relative SSB). Custom reference points (for example `HRpa`) are in `CustomRefPointName*`/`CustomRefPointValue*`. Alternative series are in `icesSAG::getCustomColumns(key)`.

## 3. Get the advice and its history

```r
asd_get <- function(service, ...) {
  query <- list(...)
  url <- paste0("https://asd.ices.dk/API/", service)
  if (length(query)) {
    url <- paste0(url, "?", paste0(names(query), "=", vapply(query, utils::URLencode, "", reserved = TRUE), collapse = "&"))
  }
  jsonlite::fromJSON(url) |> tibble::as_tibble()
}

advice_history <- asd_get("getAdviceViewRecord", stockcode = "ghl.27.561214") |>
  dplyr::filter(adviceStatus == "Advice") |>                       # drop "Replaced" records
  dplyr::transmute(
    assessment_year = assessmentYear, advice_key = adviceKey, assessment_key = assessmentKey,
    from = as.Date(adviceApplicableFrom), until = as.Date(adviceApplicableUntil),
    basis = adviceCategory, advice = as.numeric(adviceValue), unit = adviceValueUnit,
    sentence = adviceSentence, doi = adviceDOI
  ) |>
  dplyr::arrange(from)

scenarios <- asd_get(paste0("getCatchScenariosTable/", dplyr::last(advice_history$advice_key)))
```

`getAdviceViewRecord` also takes `assessmentKey =` or `stockcode =` with `year =`. The scenario table is long: one row per scenario (`cS_Label`, `cS_Basis`) and quantity (`aK_Label`, `yearLabel`, `unit`, `value`); pivot it wider for an advice-sheet table. Multi-year advice gives one record per assessment covering two years (`from`/`until`). Advice is not always a number (`adviceValue` may be text or empty for zero-catch or "no advice" records); keep `sentence` and check it.

For an advice-sheet "history of advice" table (`academic-advice-sheet`, `spict-advice-sheet`), ASD supplies year, basis and advised catch. The ICES landings and catch columns come from `summary_tbl` or `ices-catches`; the TAC and the agreed catch come from the management body, so leave them for the user. ASD starts around 2017: take earlier rows from the previous advice sheet and say so.

## Pitfalls

- **JRN-AFWG stocks stop around 2021.** In SAG, `cod.27.1-2`, `had.27.1-2`, `ghl.27.1-2`, `cap.27.1-2`, `pra.27.1-2` (2021) and `reb.27.1-2` (2020) stop there, while `pok.27.1-2`, `reg.27.1-2`, `lin.27.1-2`, `usk.27.1-2` and `cod.27.1-2.coastN` continue in ICES (checked December 2026). Later assessments and advice come from the Joint Russian–Norwegian Arctic Fisheries Working Group (JRN-AFWG) and IMR–VNIRO, outside ICES. Say so instead of reporting "no data"; the numbers are in the JRN-AFWG report.
- **Missing years are normal**: biennial or multi-annual advice, stocks moved between categories, renamed or split stocks (`knowledge/stock-codes.md`). Check `AssessmentYear` before calling a year "latest".
- **Assessment catches are not official catches.** SAG `catches`/`landings`/`discards` are the working group's estimates (may include unallocated removals and discards). Official nominal landings by country come from `ices-catches`; SAG `OfficialLandings` (in `getStockDownloadData`) is often empty.
- **Column names differ between functions** (`catches` in the summary table, `Catches` in the download data). Select by name, never by position.
- **Never write to SAG or ASD.** `uploadStock`, `setSAGSettingForAStock`, `sag_use_token` and the ASD upload functions change ICES records; they are out of scope even when the user has a token.
- **Data policy and citation.** ICES data are open (ICES data policy); cite the advice by its DOI and the assessment by the expert-group report. Do not present SAG figures as your own results.

## Provenance

Record in the project's data report or memory, for every pull: stock code, `AssessmentKey`, `SAGStamp`, `adviceKey`, advice DOI, `Purpose`, and the download date. SAG records can be updated after publication (`ModifiedDate`), so save the pulled tables to `data/source/` (`readr::write_rds`) and work from the saved copy.
