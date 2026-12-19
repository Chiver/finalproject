#' data from CDC on homicide rates by state by year
#' @note This data frame describes murder rates over time in the 50 states and D.C. 
#' The dataset is available at [https://www.cdc.gov/nchs/state-stats/deaths/homicide.html](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html).  
#' @format data.frame
#' @docType data
"cdcmurd"

#' data from CDC on rates of mortality by firearm by state by year
#' @note This data frame describes murder rates over time in the 50 states and D.C. 
#' The dataset is available at [https://www.cdc.gov/nchs/state-stats/deaths/firearms.html](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html)
#' @format data.frame
#' @docType data
"cdcfiremort"

#' data from RAND corporation on historical record of state legislatures actions on firearms control
#' @note This data.frame has dates, statute text extracts, and interpretive categories.
#' The dataset was retrieved from [RAND corporation site](https://www.rand.org/pubs/tools/TLA243-2-v4.html)
#' @format data.frame
#' @docType data
"gunleg"

#' data from CDC on waterborne and foodborne illness events
#' @note The source is `https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`
#' Run the example to see metadata labels.
#' @examples
#' data("waterborne", package="finalproject")
#' unique(unlist(lapply(waterborne, names)))
#' waterborne[[1]]
"waterborne"

#' CPSC consumer product recalls, 2015-2025
#'
#' One row per recall announced by the U.S. Consumer Product Safety Commission
#' (CPSC) with a recall date from 2015-01-01 through 2025-12-31. The records
#' were retrieved on 2026-12-18 from the CPSC Recall Retrieval Web Service
#' (`https://www.saferproducts.gov/RestWebServices/Recall?format=json&RecallDateStart=2015-01-01&RecallDateEnd=2025-12-31`),
#' a public API that needs no key. The script `inst/scripts/make_cpscrecalls.R`
#' rebuilds the dataset. The nested lists of each recall were pasted together
#' with `"; "`; no text was recoded. Use [code_cpsc()] to add the analysis
#' variables.
#'
#' @format A data.frame with 3231 rows and 17 columns:
#' \describe{
#'   \item{recall_id}{CPSC internal recall identifier (integer)}
#'   \item{recall_number}{public recall number, for example `"26156"`}
#'   \item{recall_date}{date of the recall announcement (Date)}
#'   \item{title}{headline of the recall notice}
#'   \item{product_name}{name of the recalled product}
#'   \item{product_type}{CPSC product type; empty for most recalls}
#'   \item{units_text}{statement of the number of units recalled}
#'   \item{hazard_text}{hazard statement}
#'   \item{injuries_text}{statement of reported incidents and injuries}
#'   \item{sold_at_text}{the "Sold At" statement: retailers, sale dates and price}
#'   \item{manufacturers, importers, distributors}{firm names}
#'   \item{countries}{manufacturing countries, separated by `"; "`}
#'   \item{remedy_options}{remedies offered (refund, repair, replace)}
#'   \item{joint_recall}{TRUE when the notice links to a recall in another jurisdiction (for example Health Canada)}
#'   \item{url}{address of the recall notice on cpsc.gov}
#' }
#' @source U.S. Consumer Product Safety Commission, <https://www.cpsc.gov/Recalls/CPSC-Recalls-Application-Program-Interface-API-Information>
#' @examples
#' data("cpscrecalls", package = "finalproject")
#' table(format(cpscrecalls$recall_date, "%Y"))
#' attr(cpscrecalls, "retrieved")
"cpscrecalls"
