#' Download CPSC recall records and flatten them to a data frame
#'
#' Queries the U.S. Consumer Product Safety Commission (CPSC) Recall Retrieval
#' Web Service at SaferProducts.gov. The service is public and needs no key.
#' The nested JSON is flattened to one row per recall with [flatten_cpsc()].
#'
#' @param start,end first and last recall date to retrieve, as `"YYYY-MM-DD"`.
#' @param file optional path to a JSON file that was saved from the API. When it
#'   is given, no request is made and the file is read instead.
#' @return a data.frame with one row per recall; see [cpscrecalls] for the columns.
#' @examples
#' \dontrun{
#' rec <- fetch_cpsc_recalls("2025-01-01", "2025-03-31")
#' dim(rec)
#' }
#' @export
fetch_cpsc_recalls <- function(start = "2015-01-01", end = "2025-12-31", file = NULL) {
  if (!requireNamespace("jsonlite", quietly = TRUE))
    stop("the jsonlite package is needed to read the CPSC API")
  src <- if (is.null(file)) {
    sprintf(
      "https://www.saferproducts.gov/RestWebServices/Recall?format=json&RecallDateStart=%s&RecallDateEnd=%s",
      start, end)
  } else file
  x <- jsonlite::fromJSON(src, simplifyVector = FALSE)
  flatten_cpsc(x)
}

#' Flatten the nested CPSC recall JSON
#'
#' Each recall in the API response holds several lists (products, injuries,
#' retailers, manufacturer countries and so on). This function pastes the
#' elements of each list together with `"; "` so that a recall is one row.
#' No text is recoded here.
#'
#' @param x the list returned by `jsonlite::fromJSON(..., simplifyVector = FALSE)`
#'   for a CPSC recall query.
#' @return a data.frame with one row per recall.
#' @export
flatten_cpsc <- function(x) {
  chr <- function(v) if (is.null(v) || length(v) == 0) NA_character_ else as.character(v)
  pull <- function(lst, field) {
    if (length(lst) == 0) return(NA_character_)
    v <- unlist(lapply(lst, function(e) e[[field]]))
    v <- v[!is.na(v) & nzchar(trimws(v))]
    if (length(v) == 0) NA_character_ else paste(trimws(v), collapse = "; ")
  }
  rows <- lapply(x, function(r) {
    data.frame(
      recall_id = as.integer(chr(r$RecallID)),
      recall_number = chr(r$RecallNumber),
      recall_date = as.Date(substr(chr(r$RecallDate), 1, 10)),
      title = chr(r$Title),
      product_name = pull(r$Products, "Name"),
      product_type = pull(r$Products, "Type"),
      units_text = pull(r$Products, "NumberOfUnits"),
      hazard_text = pull(r$Hazards, "Name"),
      injuries_text = pull(r$Injuries, "Name"),
      sold_at_text = pull(r$Retailers, "Name"),
      manufacturers = pull(r$Manufacturers, "Name"),
      importers = pull(r$Importers, "Name"),
      distributors = pull(r$Distributors, "Name"),
      countries = pull(r$ManufacturerCountries, "Country"),
      remedy_options = pull(r$RemedyOptions, "Option"),
      joint_recall = length(r$Inconjunctions) > 0,
      url = chr(r$URL),
      stringsAsFactors = FALSE
    )
  })
  out <- do.call(rbind, rows)
  out <- out[order(out$recall_date, out$recall_id), ]
  rownames(out) <- NULL
  out
}

#' Classify the sales channel of a recall from its "Sold At" text
#'
#' Applies a fixed dictionary of regular expressions to the free-text "Sold At"
#' statement of a CPSC recall notice (for example, "Sold exclusively online at
#' Amazon.com from March 2021 through May 2023"). A statement is flagged as
#' *online* when it mentions online sale, a web address or a marketplace, and as
#' *physical* when it mentions stores, dealers, showrooms or similar outlets.
#' Phrases such as "online stores" are removed before the physical check.
#'
#' @param sold_at character vector of "Sold At" statements.
#' @return a factor with levels `"Offline only"`, `"Omnichannel"`,
#'   `"Online only"` and `"Unknown"` (missing or empty text).
#' @examples
#' classify_channel(c(
#'   "Exclusively online at Amazon.com from March 2021 through May 2023 for about $30.",
#'   "Home Depot stores nationwide and online at Amazon.com for about $30.",
#'   "Authorized Kubota dealers nationwide from June 2015 through June 2017.",
#'   NA))
#' @export
classify_channel <- function(sold_at) {
  s <- tolower(ifelse(is.na(sold_at), "", sold_at))
  online_rx <- paste(
    "online", "on-line", "internet", "web ?site", "www\\.", "https?:",
    "\\.com\\b", "\\.net\\b", "\\.org\\b", "\\.ca\\b", "\\.us\\b", "\\.co\\b",
    "amazon", "ebay", "etsy", "temu", "shein", "aliexpress", "tiktok",
    "wayfair", "wish\\b", "alibaba", "e-?commerce", "mobile app",
    sep = "|")
  s_phys <- gsub(
    "(online|web|internet|e-?commerce)[ -]?(stores?|retailers?|shops?|marketplaces?|outlets?)",
    " ", s)
  phys_rx <- paste(
    "\\bstores?\\b", "dealers?\\b", "dealerships?", "showrooms?", "distributors?",
    "retailers?\\b", "\\bshops?\\b", "clubs?\\b", "supermarkets?", "pharmac",
    "\\boutlets?\\b", "catalog", "contractors?", "installers?", "builders?",
    "door-to-door", "sales representatives?", "boutiques?", "warehouses?",
    "nationwide", "wholesalers?", "resellers?", "direct sales", "trade shows?",
    "\\bfairs?\\b", "kiosks?",
    sep = "|")
  online <- grepl(online_rx, s)
  phys <- grepl(phys_rx, s_phys)
  out <- ifelse(!nzchar(trimws(s)), "Unknown",
         ifelse(online & phys, "Omnichannel",
         ifelse(online, "Online only", "Offline only")))
  factor(out, levels = c("Offline only", "Omnichannel", "Online only", "Unknown"))
}

#' Classify where a recalled product was made
#'
#' @param countries character vector with the manufacturing countries of each
#'   recall, separated by `"; "` (the `countries` column of [cpscrecalls]).
#' @return a factor with levels `"United States"` (made only in the U.S.),
#'   `"Imported"` (at least one other country listed) and `"Unknown"`.
#' @examples
#' classify_origin(c("China", "United States", "United States; Mexico", NA))
#' @export
classify_origin <- function(countries) {
  parts <- strsplit(ifelse(is.na(countries), "", countries), ";\\s*")
  out <- vapply(parts, function(p) {
    p <- trimws(p); p <- p[nzchar(p)]
    if (length(p) == 0) return("Unknown")
    us <- grepl("^(united states|usa|u\\.s\\.a?\\.?)", tolower(p))
    if (all(us)) "United States" else "Imported"
  }, character(1))
  factor(out, levels = c("United States", "Imported", "Unknown"))
}

.num_words <- c(one = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7,
                eight = 8, nine = 9, ten = 10, eleven = 11, twelve = 12,
                thirteen = 13, fourteen = 14, fifteen = 15, sixteen = 16,
                seventeen = 17, eighteen = 18, nineteen = 19, twenty = 20)

#' Parse the "Injuries" statement of a recall notice
#'
#' Turns the free-text incident and injury statement of a CPSC recall into
#' analysis variables. Negated phrases ("No injuries have been reported",
#' "no injuries or deaths", "None reported") are removed first. The remaining
#' text is then searched for words that describe bodily harm.
#'
#' @param text character vector of injury statements.
#' @return a data.frame with one row per element of `text` and the columns
#'   `any_injury` (logical: at least one injury, illness or death reported),
#'   `any_death` (logical) and `n_incidents` (the first count of reports,
#'   incidents or complaints named in the text; 0 when none are reported and
#'   `NA` when no count can be read).
#' @examples
#' parse_injuries(c(
#'   "None reported",
#'   "The firm has received seven reports of overheating. No injuries have been reported.",
#'   "CPSC has received 31 reports of flame jetting, resulting in 19 burn injuries."))
#' @export
parse_injuries <- function(text) {
  s <- tolower(ifelse(is.na(text), "", text))
  s <- gsub("[\u2018\u2019]", "'", s)
  harm_noun <- "(injur\\w*|death\\w*|fatalit\\w*|illness\\w*|incidents?|property damage|harm)"
  neg_rx <- paste0(
    "\\b(no|none|not aware of any|not received any|without|zero)\\b",
    "(\\s+[a-z'-]+){0,5}?\\s+", harm_noun,
    "((\\s*,\\s*|\\s+or\\s+|\\s+and\\s+|\\s+nor\\s+|\\s*,\\s*or\\s+)(\\s*[a-z'-]+\\s+){0,2}?", harm_noun, ")*")
  s_pos <- gsub(neg_rx, " ", s, perl = TRUE)
  s_pos <- gsub("none( have been| were)? reported", " ", s_pos)
  injury_rx <- paste(
    "injur", "death", "\\bdied\\b", "fatal", "\\bkilled\\b", "\\bburn(s|ed)?\\b",
    "lacerat", "fractur", "bruis", "concussion", "amputat", "stitches",
    "hospitali", "emergency room", "medical (attention|treatment|care)",
    "suffocat", "drown", "electric(al)? shock", "\\bshocked\\b", "broken (bone|arm|leg|wrist|ankle|tooth|teeth|nose|finger)",
    "sprain", "abrasion", "contusion", "\\bcuts?\\b", "illness", "\\bsick",
    "blister", "\\brash", "poison", "surgery", "\\bbleeding", "chipped t",
    sep = "|")
  death_rx <- "death|\\bdied\\b|fatal|\\bkilled\\b"
  any_injury <- grepl(injury_rx, s_pos)
  any_death <- grepl(death_rx, s_pos)
  # number of reports, incidents or complaints
  words <- paste(names(.num_words), collapse = "|")
  cnt_rx <- paste0("\\b(\\d[\\d,]*|", words, ")\\s+(additional\\s+|consumer\\s+|customer\\s+|known\\s+)?(reports?|incidents?|complaints?|cases?)")
  m <- regmatches(s, regexpr(cnt_rx, s, perl = TRUE))
  n <- rep(NA_real_, length(s))
  has <- grepl(cnt_rx, s, perl = TRUE)
  tok <- sub("\\s.*$", "", m)
  val <- ifelse(tok %in% names(.num_words), .num_words[tok],
                suppressWarnings(as.numeric(gsub(",", "", tok))))
  n[has] <- val
  none <- !has & !any_injury &
    grepl("none reported|no (incidents|injuries|reports)|none\\b", s)
  n[none] <- 0
  empty <- !nzchar(trimws(s))
  any_injury[empty] <- NA
  any_death[empty] <- NA
  data.frame(any_injury = any_injury, any_death = any_death, n_incidents = n)
}

#' Parse the number of recalled units
#'
#' Reads the first number in the "units" statement of a recall, for example
#' `"About 472,850 (In addition, about 23,280 were sold in Canada)"` gives
#' 472850 and `"About 1.2 million"` gives 1200000.
#'
#' @param text character vector of unit statements.
#' @return numeric vector; `NA` when no number can be read.
#' @examples
#' parse_units(c("About 472,850 (In addition, about 23,280 were sold in Canada)",
#'               "About 1.2 million", "Unknown"))
#' @export
parse_units <- function(text) {
  s <- tolower(ifelse(is.na(text), "", text))
  rx <- "\\d[\\d,]*(\\.\\d+)?(\\s*(million|billion))?"
  has <- grepl(rx, s, perl = TRUE)
  m <- regmatches(s, regexpr(rx, s, perl = TRUE))
  num <- suppressWarnings(as.numeric(gsub(",", "", sub("\\s*(million|billion)", "", m))))
  mult <- ifelse(grepl("million", m), 1e6, ifelse(grepl("billion", m), 1e9, 1))
  out <- rep(NA_real_, length(s))
  out[has] <- num * mult
  out
}

#' Assign a product category from the recall title
#'
#' The CPSC product type field is empty for most recalls, so the category is
#' derived from keywords in the recall title and product name. The first
#' matching category in this order is used: micromobility and batteries,
#' children's products and toys, furniture, household appliances and electrical,
#' clothing and textiles, vehicles and outdoor power equipment, other.
#'
#' @param text character vector, usually `paste(title, product_name)`.
#' @return a factor of product categories.
#' @examples
#' classify_product(c("E-Bike Batteries Recalled Due to Fire Hazard",
#'                    "Children's Pajamas Recalled", "18-Drawer Dressers Recalled"))
#' @export
classify_product <- function(text) {
  s <- tolower(ifelse(is.na(text), "", text))
  rules <- list(
    "Micromobility & batteries" = "e-?bikes?\\b|electric (bike|bicycle|scooter|skateboard|unicycle)|e-?scooter|hoverboard|self-balancing|lithium|batter(y|ies)|power ?banks?|\\bchargers?\\b|power stations?",
    "Children's products & toys" = "child|\\bkids?\\b|infant|\\bbab(y|ies)\\b|toddler|crib|stroller|\\btoys?\\b|pacifier|bassinet|nursery|high ?chair|teether|rattle|youth|\\bboys?\\b|\\bgirls?\\b|juvenile|play ?(yard|set|pen)|swing|doll|magnet|loungers?",
    "Furniture" = "dresser|chairs?\\b|stools?\\b|\\btables?\\b|\\bbeds?\\b|bunk|sofa|furniture|\\bdesks?\\b|bookcase|mattress|\\bchests?\\b|cabinet|shel(f|ves)|\\bbench|recliner|futon|nightstand",
    "Appliances & electrical" = "heater|\\bovens?\\b|\\branges?\\b|refrigerator|dishwasher|washer|dryer|blender|cooker|fryer|toaster|microwave|dehumidifier|\\bfans?\\b|vacuum|kettle|coffee|grill|generator|\\blamps?\\b|light|appliance|adapter|power strip|extension cord|cooktop|stove|furnace|boiler|air conditioner|thermostat|outlet|circuit|smoke alarm|detector|candle|fire pit",
    "Clothing & textiles" = "pajama|sleepwear|nightgown|\\brobes?\\b|hood(ie|ed)|jacket|sweatshirt|garment|clothing|apparel|\\bpants\\b|\\bdress(es)?\\b|blanket|shoes|boots|socks|sandals|\\bshirts?\\b|sweater|scar(f|ves)|rug|curtain",
    "Vehicles & outdoor power" = "vehicle|\\batvs?\\b|\\brovs?\\b|\\butvs?\\b|snowmobile|mower|tractor|golf car|motorcycle|bicycle|\\bbikes?\\b|helmet|side-by-side|off-road|chain ?saw|trimmer|blower|snow ?thrower|scooter|trailer|kayak|\\bboat"
  )
  out <- rep("Other", length(s))
  for (k in rev(names(rules))) out[grepl(rules[[k]], s, perl = TRUE)] <- k
  factor(out, levels = c(names(rules), "Other"))
}

#' Assign a primary hazard type from the hazard statement
#'
#' @param text character vector of hazard statements.
#' @return a factor of hazard types. When several hazards are named, the first
#'   match in the order of the factor levels is used.
#' @examples
#' classify_hazard(c("The battery can overheat, posing fire and burn hazards.",
#'                   "Small parts can detach, posing a choking hazard."))
#' @export
classify_hazard <- function(text) {
  s <- tolower(ifelse(is.na(text), "", text))
  rules <- list(
    "Fire/burn" = "\\bfires?\\b|burn|overheat|flame|flammab|scald|explo|ignit|thermal",
    "Choking/ingestion" = "chok|ingest|swallow|magnet|aspirat|small parts",
    "Suffocation/strangulation/entrapment" = "strangul|suffocat|entrap|asphyx|drown",
    "Fall/crash/tip-over" = "\\bfall|crash|tip-?over|tip over|collaps|loss of control|lose control|collision",
    "Chemical/poisoning" = "\\blead\\b|chemical|poison|carbon monoxide|phthalate|toxic|mold|bacteri|child-resistant|child resistant",
    "Electric shock" = "shock|electrocut",
    "Laceration/impact" = "lacerat|\\bcut|impact|projectile|shatter|break|broken|amputat|pinch|crush|injur"
  )
  out <- rep("Other", length(s))
  for (k in rev(names(rules))) out[grepl(rules[[k]], s, perl = TRUE)] <- k
  factor(out, levels = c(names(rules), "Other"))
}

#' Add the analysis variables to the flattened CPSC recalls
#'
#' Runs [classify_channel()], [classify_origin()], [parse_injuries()],
#' [parse_units()], [classify_product()] and [classify_hazard()] on the raw
#' text columns of [cpscrecalls] and builds the exposure used in the
#' cross-border e-commerce vignette.
#'
#' @param x a data.frame like [cpscrecalls].
#' @return `x` with added columns `year`, `channel`, `origin`, `exposure`,
#'   `any_injury`, `any_death`, `n_incidents`, `units`, `category`,
#'   `for_children` and `hazard`.
#' @examples
#' data("cpscrecalls", package = "finalproject")
#' rec <- code_cpsc(cpscrecalls)
#' table(rec$exposure)
#' @export
code_cpsc <- function(x) {
  x$year <- as.integer(format(x$recall_date, "%Y"))
  x$channel <- classify_channel(x$sold_at_text)
  x$origin <- classify_origin(x$countries)
  ch <- as.character(x$channel); og <- as.character(x$origin)
  ex <- ifelse(ch == "Unknown", "Unknown",
        ifelse(ch == "Offline only", "Offline only",
        ifelse(ch == "Omnichannel", "Omnichannel",
        ifelse(og == "Imported", "Cross-border online-only",
        ifelse(og == "United States", "Domestic online-only", "Unknown")))))
  x$exposure <- factor(ex, levels = c("Offline only", "Omnichannel",
                                      "Domestic online-only",
                                      "Cross-border online-only", "Unknown"))
  x <- cbind(x, parse_injuries(x$injuries_text))
  x$units <- parse_units(x$units_text)
  txt <- paste(x$title, ifelse(is.na(x$product_name), "", x$product_name))
  x$category <- classify_product(txt)
  x$for_children <- grepl(
    "child|\\bkids?\\b|infant|\\bbab(y|ies)\\b|toddler|crib|stroller|\\btoys?\\b|pacifier|bassinet|nursery|high ?chair|teether|rattle|youth|\\bboys?\\b|\\bgirls?\\b|juvenile",
    tolower(txt), perl = TRUE)
  x$hazard <- classify_hazard(x$hazard_text)
  x
}
