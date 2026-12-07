# ICES catch statistics files

Download page: ICES Dataset collections → Catch statistics (`https://www.ices.dk/data/dataset-collections/Pages/Fish-catch-and-stock-assessment.aspx`). Use the `www.ices.dk` host; `ices.dk` redirects to the home page.

## Official nominal catches (`OfficialNominalCatches.zip`)

Contents (2026 edition): `ICESCatchDataset2006-2024.csv`, `AreaAggregationRules.xlsx`, `CatchStatistics2006-2024_MetadataInfo.xlsx` (code lists), `CatchStatistics2006-2024_Factsheet.pdf`, `ReadMe_2026.pdf`, `VersionsLog_2026.txt`.

CSV: wide, one row per `Species` (ASFIS 3-letter) × `Area` × `Country` (ISO 2-letter) × `Units` (`TLW`, tonnes live weight), then one column per year, newest first. Values are numbers or `0 c` (confidential). About 19 rows have `Units` = `NA`.

Areas are FAO area 27 codes at every level: `27`, subarea `27.2`, division `27.2.a`, subdivision `27.2.a.2`, and `_NK` (not known) rows such as `27.2.a_NK`. Parent rows contain their children and `_NK` rows. `AreaAggregationRules.xlsx` gives the rules. Parent and child sums can differ by rounding or by reporting at parent level only.

Data come from Eurostat and national submissions; they are not corrected for unreported catches. Country gaps are listed in `VersionsLog`.

## Historical landings 1950–2010 (`HistoricalLandings1950-2010.zip`)

`ICES_1950-2010.csv`: wide, `Country` (English name), `Species` (English common name), `Division` (Roman numerals with spaces, for example `II a`, `II b (not specified)`, `III b  Baltic 23`), then 1950–2010. Flags: `.` not available, `-` zero or nil, `<0.5` under half a tonne, `ns` not specified. `ICES.txt` documents the file. An older 1903–1949 file (`ICES1903-49.zip`) exists on the same page.

## Preliminary catches

ICES also publishes preliminary catches for the latest year for a limited species list (data.ices.dk, "Preliminary catch statistics"). The download address used by icesFO (`data.ices.dk/rec12/download/<year>preliminaryCatchStatistics.csv`) returned 404 in December 2026; find the current link on the Catch statistics page, use the figures only when the official file does not yet cover the year, and label them preliminary.
