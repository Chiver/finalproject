# Build data/cpscrecalls.rda from the CPSC Recall Retrieval Web Service.
#
# Source:  https://www.saferproducts.gov/RestWebServices/Recall
# Query:   format=json, RecallDateStart=2015-01-01, RecallDateEnd=2025-12-31
# Access:  public, no API key
# Retrieved for this package on 2026-12-18.
#
# Run from the package root:  Rscript inst/scripts/make_cpscrecalls.R
# The raw JSON is not edited. flatten_cpsc() only pastes the nested lists of a
# recall into one row. All recoding is done later by code_cpsc().

source("R/cpsc.R")

query <- list(start = "2015-01-01", end = "2025-12-31")
json <- Sys.getenv("CPSC_JSON", "")   # optional path to a saved API response

cpscrecalls <- if (nzchar(json)) {
  fetch_cpsc_recalls(file = json)
} else {
  fetch_cpsc_recalls(query$start, query$end)
}

attr(cpscrecalls, "source") <-
  "https://www.saferproducts.gov/RestWebServices/Recall?format=json&RecallDateStart=2015-01-01&RecallDateEnd=2025-12-31"
attr(cpscrecalls, "retrieved") <- as.Date("2026-12-18")

save(cpscrecalls, file = "data/cpscrecalls.rda", compress = "xz")
cat("saved", nrow(cpscrecalls), "recalls\n")
