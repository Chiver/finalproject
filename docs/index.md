# finalproject

**Product safety in cross-border e-commerce, and supply-chain reach in
foodborne outbreaks**

BST260 final project, Harvard T.H. Chan School of Public Health, Fall
2026. Author: Zipiao Wan ([Chiver](https://github.com/Chiver)).

Welcome. This site is an R package and a set of reports built with
[pkgdown](https://pkgdown.r-lib.org). It asks one question in two
settings: when a product reaches people through a long supply chain,
does the public safety record show more harm?

## Start here

| Report | Data | Question |
|----|----|----|
| [Product safety in cross-border e-commerce](https://chiver.github.io/finalproject/articles/cpsc_crossborder.html) | 3,231 recall notices from the U.S. Consumer Product Safety Commission (CPSC), 2015-2025 | Are recalls of imported products sold only online more likely to involve reported injuries than recalls of products not sold online? |
| [Multistate foodborne outbreaks](https://chiver.github.io/finalproject/articles/nors_multistate.html) | CDC National Outbreak Reporting System (NORS), the class `waterborne` dataset | Are multistate foodborne outbreaks associated with a higher proportion of ill persons hospitalized than single-state outbreaks? |

Each report has the same parts: the investigative objective, data
provenance, descriptive statistics, models, findings and limitations.
Both include interactive tables and graphics that you can search, sort
and hover over.

The [project
proposal](https://chiver.github.io/finalproject/articles/proposal.html)
gives the plan that was fixed before the analysis, and the reports say
where the work departed from it.

## Main findings

**Consumer products.** Recalls of imported products sold only online
grew from 15 in 2015 to 204 in 2025, when they were almost half of all
CPSC recalls. They are *not* more likely to report an injury: 15.5% do,
compared with 21.8% of recalls of products not sold online. After
adjustment for product category, year, units recalled and children’s
products, the odds ratio is 0.84 (95% CI 0.62 to 1.14). These recalls
cover fewer units and more often cite a product that fails a mandatory
standard. Recalls need a firm that cooperates, so the most hazardous
cross-border products are probably missing from this record. The result
is about what gets recalled, not about how safe the products are.

**Food.** Of 24,729 foodborne outbreaks reported from 1998 to 2023, 778
were multistate. Among people with known hospitalization status, 29.2%
were hospitalized in multistate outbreaks and 4.5% in single-state
outbreaks (unadjusted odds ratio 8.74, 95% CI 8.15 to 9.38). Adjustment
for etiology, period and food category reduces the odds ratio to 2.29
(95% CI 2.09 to 2.50). Much of the gap reflects which pathogens cause
multistate outbreaks and how those outbreaks are detected, since
laboratory surveillance finds severe, culture-confirmed cases first.

## Explore the data yourself

``` r

# install.packages("devtools")
devtools::install_github("Chiver/finalproject")
library(finalproject)

# CPSC recalls, one row per recall, with the raw notice text
data("cpscrecalls", package = "finalproject")
rec <- code_cpsc(cpscrecalls)     # adds channel, origin, injury and category codes
table(rec$exposure, rec$any_injury)

# CDC NORS outbreaks as one tidy data frame
data("waterborne", package = "finalproject")
nors <- tidy_waterborne(waterborne)
table(nors$primary_mode, nors$multistate)
```

The [function
reference](https://chiver.github.io/finalproject/reference/index.html)
documents every dataset and function, including the text rules that code
sales channel and reported injuries.

## Where the data come from

| Dataset | Source | How it is stored |
|----|----|----|
| `cpscrecalls` | CPSC Recall Retrieval Web Service, `https://www.saferproducts.gov/RestWebServices/Recall` (public, no key), recall dates 2015-01-01 to 2025-12-31, retrieved 2026-12-18 | Built by `inst/scripts/make_cpscrecalls.R` |
| `waterborne` | CDC NORS through the Socrata API, `https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json` | Shipped with the BST260 course template |

The package also keeps the other class datasets from the template
(`cdcmurd`, `cdcfiremort`, `gunleg`). They are not used in the reports.

## Repository layout

- `vignettes/`: the reports and the proposal, written in Quarto
- `R/`: documented functions that fetch, tidy and code the data
- `data/`: the datasets
- `inst/scripts/`: the script that rebuilds the CPSC dataset from the
  API
- `docs/`: the rendered pkgdown site served by GitHub Pages

Questions and comments are welcome by email to the author (see the
[authors page](https://chiver.github.io/finalproject/authors.html)).
