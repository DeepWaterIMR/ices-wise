# SAG web services (icesSAG)

Base URL `https://sag.ices.dk/SAG_API/api`; API documentation `https://sag.ices.dk/sag_api/docs/swagger/index.html`. All read services are public. Checked in December 2026 against icesSAG 1.6.2 (the CRAN release) and the 1.6.6 source on GitHub and r-universe. `icesSAG::sag_messages(TRUE)` prints every URL called.

| Function | Service | Returns (key columns) |
|---|---|---|
| `getListStocks(year)` | `StockList?year=` | One row per assessment: `AssessmentKey`, `StockKeyLabel`, `StockDescription`, `SpeciesName`, `AssessmentYear`, `Purpose`, `Status`, `ModelType`, `ModelName`, `SAGStamp`, `LinkToAdvice`, `ModifiedDate` |
| `findAssessmentKey(stock, year, regex, full)` | `StockList` for each year | Keys, or the stock list rows with `full = TRUE`. Matches `stock` against label, description and species name |
| `getLatestStockAdviceList()` | `LatestStockAdviceList` | Latest published assessment per stock (same columns as the stock list) |
| `getSummaryTable(key)` | `SummaryTable?assessmentKey=` | `Year`, `recruitment` (+`low_`/`high_`), `SSB` (+bounds), `F` (+bounds), `catches`, `landings`, `discards`, `IBC`, `Unallocated_Removals`, `LandingsBMS`, `TBiomass`, `units`, `stockSizeDescription`, `stockSizeUnits`, `fishingPressureDescription`, `Fage`, `recruitment_age` |
| `getFishStockReferencePoints(key)` | `FishStockReferencePoints` | `Flim`, `Fpa`, `Blim`, `Bpa`, `FMSY`, `MSYBtrigger`, `Fmanagement`, `Bmanagement`, `HRMGT`, `FMGTRange_*`, `CustomRefPointName1..5`/`Value1..5`, retrospective `SSBrho`, `Fbarrho` |
| `getStockStatusValues(key)` | `StockStatusValues` | Long status table: `lineDescription`, `fishingPressure`, `stockSize`, `type`, `year`, `status`, `stockSizeStatus`, `fishingPressureStatus` |
| `getStockDownloadData(key)` | `StockDownload` | Everything in one wide table: `ICES_Areas` (`~`-separated), `SGName` (expert group), `Report`, `OfficialLandings`, `Catches`, `Landings`, `Discards`, `F_Landings`, `F_Discards`, reference points, `Custom1..n` with `CustomName`/`CustomUnits` |
| `getCustomColumns(key)` | via `StockDownload` | Custom series in long form |
| `getSAG(stock, year, data)` | wrapper | `"summary"`, `"refpts"` or `"source-data"` for many stocks and years |
| `get*Graph`, `getSAGGraphs` | graph PNGs | The ICES standard graphs as images |

Not used: `uploadStock`, `writeSAG`, `readSAGxml`, `sag_post`, `sag_use_token`, `setSAGSettingForAStock` (they write to ICES or need a token).

Notes:

- `getSummaryTable` uses lower-case `catches`/`landings`; `getStockDownloadData` uses `Catches`/`Landings`.
- Empty columns come back as `NA` of type logical or integer. Convert explicitly before arithmetic.
- `Status` other than `Published` is hidden without a token. Purposes: `Advice`, `Bench`, `InitAdvice`.
- In icesSAG 1.6.x `sag_get_cached` is not cached; repeated `year = 0` lookups each make 12+ requests.
