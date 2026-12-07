# Smoke test for the ices-wise recipes: live calls to ICES SAG, ASD and the
# catch statistics file. Exits quietly (status 0) when ICES is unreachable.
# Run: Rscript tests/smoke.R

for (pkg in c("icesSAG", "jsonlite")) {
  if (!nzchar(system.file(package = pkg))) stop("Package '", pkg, "' is not installed.")
}

online <- tryCatch(
  {
    con <- url("https://sag.ices.dk/SAG_API/api/StockList?year=2026")
    on.exit(close(con), add = TRUE)
    length(readLines(con, n = 1, warn = FALSE)) > 0
  },
  error = function(e) FALSE
)
if (!online) {
  message("SKIP: sag.ices.dk not reachable.")
  quit(status = 0)
}

check <- function(ok, what) {
  if (!isTRUE(ok)) stop("FAIL: ", what, call. = FALSE)
  message("ok: ", what)
}

icesSAG::sag_messages(FALSE)

# SAG: a published ICES stock with a recent assessment
keys <- icesSAG::findAssessmentKey("ghl.27.561214", year = 2026, regex = FALSE, full = TRUE)
keys <- keys[keys$Purpose == "Advice", ]
check(nrow(keys) >= 1, "SAG key for ghl.27.561214 (2026)")
key <- keys$AssessmentKey[1]

summary_tbl <- icesSAG::getSummaryTable(key)
check(all(c("Year", "SSB", "F", "catches", "landings", "units") %in% names(summary_tbl)), "SAG summary table columns")
refpts <- icesSAG::getFishStockReferencePoints(key)
check(all(c("Blim", "Bpa", "FMSY", "MSYBtrigger") %in% names(refpts)), "SAG reference point columns")

# ASD: advice record and scenarios for the same assessment
advice <- jsonlite::fromJSON(paste0("https://asd.ices.dk/API/getAdviceViewRecord?assessmentKey=", key))
check(is.data.frame(advice) && nrow(advice) >= 1 && "adviceValue" %in% names(advice), "ASD advice record")
scenarios <- jsonlite::fromJSON(paste0("https://asd.ices.dk/API/getCatchScenariosTable/", advice$adviceKey[1]))
check(all(c("cS_Label", "aK_Label", "value") %in% names(scenarios)), "ASD catch scenario table")

history <- jsonlite::fromJSON("https://asd.ices.dk/API/getAdviceViewRecord?stockcode=ghl.27.561214")
check(nrow(history) >= 5, "ASD advice history by stock code")

# JRN-AFWG caveat: NEA cod has no ICES assessment after 2021
cod <- icesSAG::findAssessmentKey("cod.27.1-2", year = 2022:2026, regex = FALSE, full = TRUE)
check(nrow(cod) == 0, "no SAG assessment of cod.27.1-2 after 2021 (JRN-AFWG)")

# Catch statistics file is a zip with the expected CSV
zip_path <- tempfile(fileext = ".zip")
utils::download.file(
  "https://www.ices.dk/data/Documents/CatchStats/OfficialNominalCatches.zip",
  zip_path, mode = "wb", quiet = TRUE
)
csv <- grep("ICESCatchDataset.*\\.csv$", utils::unzip(zip_path, list = TRUE)$Name, value = TRUE)
check(length(csv) == 1, "official catch zip contains ICESCatchDataset*.csv")
header <- strsplit(readLines(unz(zip_path, csv), n = 1), ",")[[1]]
check(identical(header[1:4], c("Species", "Area", "Country", "Units")), "official catch CSV header")

message("All ices-wise smoke checks passed.")
