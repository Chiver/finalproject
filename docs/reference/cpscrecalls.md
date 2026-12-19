# CPSC consumer product recalls, 2015-2025

One row per recall announced by the U.S. Consumer Product Safety
Commission (CPSC) with a recall date from 2015-01-01 through 2025-12-31.
The records were retrieved on 2026-12-18 from the CPSC Recall Retrieval
Web Service
(`https://www.saferproducts.gov/RestWebServices/Recall?format=json&RecallDateStart=2015-01-01&RecallDateEnd=2025-12-31`),
a public API that needs no key. The script
`inst/scripts/make_cpscrecalls.R` rebuilds the dataset. The nested lists
of each recall were pasted together with `"; "`; no text was recoded.
Use
[`code_cpsc()`](https://chiver.github.io/finalproject/reference/code_cpsc.md)
to add the analysis variables.

## Usage

``` r
data(cpscrecalls)
```

## Format

A data.frame with 3231 rows and 17 columns:

- recall_id:

  CPSC internal recall identifier (integer)

- recall_number:

  public recall number, for example `"26156"`

- recall_date:

  date of the recall announcement (Date)

- title:

  headline of the recall notice

- product_name:

  name of the recalled product

- product_type:

  CPSC product type; empty for most recalls

- units_text:

  statement of the number of units recalled

- hazard_text:

  hazard statement

- injuries_text:

  statement of reported incidents and injuries

- sold_at_text:

  the "Sold At" statement: retailers, sale dates and price

- manufacturers, importers, distributors:

  firm names

- countries:

  manufacturing countries, separated by `"; "`

- remedy_options:

  remedies offered (refund, repair, replace)

- joint_recall:

  TRUE when the notice links to a recall in another jurisdiction (for
  example Health Canada)

- url:

  address of the recall notice on cpsc.gov

## Source

U.S. Consumer Product Safety Commission,
<https://www.cpsc.gov/Recalls/CPSC-Recalls-Application-Program-Interface-API-Information>

## Examples

``` r
data("cpscrecalls", package = "finalproject")
table(format(cpscrecalls$recall_date, "%Y"))
#> 
#> 2015 2016 2017 2018 2019 2020 2021 2022 2023 2024 2025 
#>  305  330  280  258  241  257  219  292  324  305  420 
attr(cpscrecalls, "retrieved")
#> [1] "2026-12-18"
```
