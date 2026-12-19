#' Tidy the CDC NORS outbreak records into one data frame
#'
#' The `waterborne` dataset is a list with one element per outbreak, as
#' returned by the CDC Socrata API. Each element is a named list of character
#' values, and fields that are empty for an outbreak are simply absent. This
#' function turns that list into a rectangular data frame with one row per
#' outbreak, converts the count fields to numbers, and adds a few derived
#' variables used in the `nors_multistate` vignette.
#'
#' @param x A list of outbreak records with the structure of `waterborne`.
#' @return A data frame with one row per outbreak and these columns:
#' \describe{
#'   \item{year, month}{Numeric year and month of first illness onset.}
#'   \item{state}{Reporting state, territory, or `"Multistate"`.}
#'   \item{primary_mode}{Primary mode of transmission (Food, Water, ...).}
#'   \item{etiology, etiology_status, serotype_or_genotype}{Agent fields; several
#'     agents are separated by semicolons.}
#'   \item{setting}{Setting of exposure or food preparation.}
#'   \item{illnesses, hospitalizations, deaths}{Numeric counts.}
#'   \item{info_on_hospitalizations, info_on_deaths}{Number of ill persons for
#'     whom hospitalization or survival status was known.}
#'   \item{food_vehicle, food_contaminated_ingredient, ifsac_category}{Food
#'     fields, mostly present for foodborne outbreaks only.}
#'   \item{water_exposure, water_type, animal_type}{Fields for waterborne and
#'     animal-contact outbreaks.}
#'   \item{date}{`Date`, the first day of the outbreak month.}
#'   \item{multistate}{`TRUE` when `state` is `"Multistate"`, that is, exposure
#'     occurred in more than one state.}
#'   \item{region}{Census region from [datasets::state.region], with the District
#'     of Columbia assigned to the South. `NA` for multistate outbreaks and
#'     territories.}
#'   \item{etiology_group}{Coarse grouping of `etiology` (factor).}
#' }
#' @examples
#' data("waterborne", package = "finalproject")
#' nors <- tidy_waterborne(waterborne[1:200])
#' table(nors$primary_mode, nors$multistate)
#' @export
tidy_waterborne <- function(x) {
  fields <- c("year", "month", "state", "primary_mode", "etiology",
              "etiology_status", "serotype_or_genotype", "setting",
              "illnesses", "hospitalizations", "info_on_hospitalizations",
              "deaths", "info_on_deaths", "food_vehicle",
              "food_contaminated_ingredient", "ifsac_category",
              "water_exposure", "water_type", "animal_type")
  cols <- lapply(fields, function(f) {
    vapply(x, function(r) {
      v <- r[[f]]
      if (is.null(v) || length(v) == 0) NA_character_ else as.character(v)[1]
    }, character(1))
  })
  names(cols) <- fields
  d <- as.data.frame(cols, stringsAsFactors = FALSE)

  num <- c("year", "month", "illnesses", "hospitalizations",
           "info_on_hospitalizations", "deaths", "info_on_deaths")
  for (f in num) d[[f]] <- suppressWarnings(as.numeric(d[[f]]))

  d$date <- as.Date(sprintf("%04d-%02d-01", as.integer(d$year),
                            as.integer(d$month)))
  d$multistate <- !is.na(d$state) & d$state == "Multistate"

  reg <- as.character(datasets::state.region)[match(d$state,
                                                    datasets::state.name)]
  reg[!is.na(d$state) & d$state == "District of Columbia"] <- "South"
  d$region <- factor(reg, levels = levels(datasets::state.region))

  d$etiology_group <- etiology_group(d$etiology)
  d
}

#' Group NORS etiology strings into a few broad classes
#'
#' The NORS `etiology` field has several hundred distinct values, and outbreaks
#' with more than one agent list them separated by semicolons. This helper
#' assigns each outbreak to one broad group. Outbreaks whose listed agents fall
#' in different groups are labelled `"Multiple agents"`.
#'
#' @param etiology Character vector of NORS etiology strings.
#' @return A factor with levels Norovirus, Salmonella, STEC, Listeria,
#'   Clostridium, Campylobacter, Other bacterial, Other viral, Chemical/toxin,
#'   Parasitic, Other, Multiple agents and Unknown.
#' @examples
#' etiology_group(c("Salmonella enterica", "Norovirus Genogroup II", NA,
#'                  "Bacillus cereus;Clostridium perfringens"))
#' @export
etiology_group <- function(etiology) {
  lev <- c("Norovirus", "Salmonella", "STEC", "Listeria", "Clostridium",
           "Campylobacter", "Other bacterial", "Other viral",
           "Chemical/toxin", "Parasitic", "Other", "Multiple agents",
           "Unknown")
  one <- function(s) {
    s <- tolower(s)
    if (grepl("norovirus", s)) return("Norovirus")
    if (grepl("salmonella", s)) return("Salmonella")
    if (grepl("shiga toxin", s)) return("STEC")
    if (grepl("listeria", s)) return("Listeria")
    if (grepl("clostridium", s)) return("Clostridium")
    if (grepl("campylobacter", s)) return("Campylobacter")
    if (grepl("virus|hepatitis|sapovirus|rotavirus|astrovirus", s))
      return("Other viral")
    if (grepl("toxin|histamine|chemical|scombroid|ciguat|mycotoxin|metal|pesticide|cleaning|copper|nitrite|fluoride|monosodium|poison|puffer|tetrodotoxin|plant|herbal|niacin|sulfite|amnesic|paralytic|neurotoxic", s))
      return("Chemical/toxin")
    if (grepl("cyclospora|cryptosporidium|giardia|trichinella|toxoplasma|anisakis|parasite|entamoeba", s))
      return("Parasitic")
    if (grepl("escherichia|shigella|staphylococcus|bacillus|vibrio|yersinia|brucella|streptococcus|bacterium|enterococcus|plesiomonas|aeromonas|cronobacter|francisella|legionella|pseudomonas|mycobacterium", s))
      return("Other bacterial")
    "Other"
  }
  out <- vapply(etiology, function(e) {
    if (is.na(e) || !nzchar(e)) return("Unknown")
    parts <- trimws(strsplit(e, ";", fixed = TRUE)[[1]])
    parts <- parts[nzchar(parts)]
    if (length(parts) == 0) return("Unknown")
    g <- unique(vapply(parts, one, character(1)))
    if (length(g) == 1) g else "Multiple agents"
  }, character(1), USE.NAMES = FALSE)
  factor(out, levels = lev)
}
