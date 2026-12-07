---
name: ices-catches
description: ICES official nominal catches by species, country and ICES area (2006 onward, plus historical landings 1950–2010), and how to compare them with assessment catches. Use for "ICES catches", "official landings by country", "other nations' catches", or a catch series for spict-wise or gadget-wise.
license: MIT
---

<!-- pack-resources:start -->
**Pack resources:** the `ices-wise` root is `~/.ices-wise/config.json` → `ices_wise_path`, else `~/.fiskwise/config.json` →
`components.ices-wise.path`, else the checkout containing this skill. Paths such as `knowledge/`
are relative to that root, never `../../` from a skills folder. Use absolute paths.
<!-- pack-resources:end -->

# ICES official catch statistics

ICES publishes official nominal catches (live weight landings) reported by member countries to ICES and Eurostat, as zip files on the ICES Catch statistics page. File structure, flags and codes: `knowledge/catch-statistics.md`. Use `r-code-style` for the code.

| Need | File | Years |
|---|---|---|
| Official nominal catches | `https://www.ices.dk/data/Documents/CatchStats/OfficialNominalCatches.zip` | 2006 to last year −2 |
| Historical landings | `https://www.ices.dk/data/Documents/CatchStats/HistoricalLandings1950-2010.zip` | 1950–2010 |
| Assessment catches (working-group estimates) | `ices-stock-data` (SAG) | Stock-specific |
| Norwegian landings, sales notes and logbooks | BAIT `catch-data` | 1977 onward |

Use the `www.ices.dk` host: `ices.dk` without `www` redirects to the home page and the download silently returns HTML.

## Read the official catches

Download once per project into `data/source/` and record the date (the file is replaced every year, with revisions).

```r
zip_path <- here::here("data", "source", "ices_official_catches.zip")
if (!file.exists(zip_path)) {
  dir.create(dirname(zip_path), recursive = TRUE, showWarnings = FALSE)
  utils::download.file(
    "https://www.ices.dk/data/Documents/CatchStats/OfficialNominalCatches.zip",
    zip_path, mode = "wb"
  )
}
csv <- grep("ICESCatchDataset.*\\.csv$", utils::unzip(zip_path, list = TRUE)$Name, value = TRUE)

official <- readr::read_csv(unz(zip_path, csv), col_types = readr::cols(.default = "c")) |>
  tidyr::pivot_longer(-c(Species, Area, Country, Units), names_to = "year", values_to = "value") |>
  dplyr::mutate(
    year = as.integer(year),
    confidential = stringr::str_detect(value, "c$"),   # "0 c": reported as confidential, true value unknown
    tonnes = readr::parse_number(value)
  )
```

`Species` is the 3-letter FAO ASFIS code (`GHL` Greenland halibut, `COD`, `REB` beaked redfish), `Country` the ISO 2-letter code, `Units` `TLW` (tonnes live weight). Look up ASFIS codes rather than guessing them.

## Select the stock area without double counting

`Area` is hierarchical: each country–species has rows for `27`, the subarea (`27.2`), divisions (`27.2.a`, `27.2.b`), subdivisions and `_NK` rows (catch whose finer area is not known, for example `27.2.a_NK`). **Summing all rows counts the same catch several times.**

1. Get the stock's areas from the advice or from SAG (`getStockDownloadData(key)$ICES_Areas`, `~`-separated, for example `27.1.a ~ 27.1.b ~ 27.2.a.1 …`).
2. Use the coarsest level that matches the stock exactly: `Area %in% c("27.1", "27.2")` for a stock covering subareas 1 and 2. Parent rows include their `_NK` rows.
3. If the stock covers only part of a parent (for example `27.2.a.2`), use the finest level and report the `_NK` catch of the parent separately; do not allocate it silently.
4. Check parents against children (sum of children plus `_NK` vs parent, by year and country) and list differences above rounding.

```r
stock_catch <- official |>
  dplyr::filter(Species == "GHL", Area %in% c("27.1", "27.2")) |>
  dplyr::group_by(year, Country) |>
  dplyr::summarise(tonnes = sum(tonnes), confidential = any(confidential), .groups = "drop")
```

## Settle before using the numbers

- **Official catches are landings as reported, not the assessment catch.** They exclude discards and non-reported catches and can differ from the working group's estimates. Compare annual totals with SAG `landings`/`catches` (`ices-stock-data`) and explain differences; the working group's series is normally what the assessment uses.
- **Confidential values** (`0 c`) are zeros in the file but not zero catches (IE, LV, FO, ES, PT in recent years). Flag years where they occur for the stock.
- **Gaps by country.** Some countries are missing in some years (for example Iceland 2021–2022). Read `VersionsLog_*.txt` and `ReadMe_*.pdf` inside the zip for the version in hand.
- **Splice with historical landings** (1950–2010): that file uses country and species names, Roman-numeral divisions (`II a`, `II b (not specified)`) and flags (`.` not available, `-` zero, `<0.5`, `ns`). Map names and areas once, compare the 2006–2010 overlap, and record the splice rule.
- **Norway**: for Norwegian landings by gear or vessel, use BAIT `catch-data`; the ICES file gives country totals only.

## Outputs the assessment packs read

| Consumer | File | Shape |
|---|---|---|
| spict-wise | `data/output/<stock>_catches.rds` | `year` (integer), `total` (tonnes), no missing years |
| spict-wise | `data/output/<stock>_landings.rds` | One row per year, one column per country, plus `Other` |
| gadget-wise | `data/source/landings.csv` | `year`, `fleet`, `tonnes` |

Record the file version (zip date, `VersionsLog`), the area rule, the confidential-flag years and the download date in the project's data report or memory.
