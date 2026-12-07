# ICES stock codes

Since 2017 ICES stock codes are `<species>.<FAO area>.<ICES areas>`, for example `ghl.27.561214` (Greenland halibut, area 27, subareas 5, 6, 12 and 14) or `cod.27.1-2` (cod, subareas 1–2). The species part is the lower-case FAO ASFIS code. A suffix marks a component (`cod.27.1-2.coastN`).

Before 2017 SAG used short codes such as `ghl-arct`, `ghl-grn`, `cod-arct`. A search by the new code therefore misses 2015–2016 assessments: search by species name or description for those years, and link old and new codes through `StockKey` (constant for a stock) or the advice sheet.

Stocks are renamed, merged or split at benchmarks. Before building a time series across years, list all codes the stock has had (`findAssessmentKey(species_name, year = 0, full = TRUE)` and the `StockDescription`) and confirm the area definition is the same.

The ICES Stock Information Database (`icesSD::getSD()`, `https://sid.ices.dk`) holds the official code list with expert group, data category and advice release dates; install `icesSD` only when that information is needed.
