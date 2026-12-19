# Product safety in cross-border e-commerce: CPSC recalls, 2015-2025

## Investigative objective

A growing share of U.S. consumer purchases is made on online
marketplaces, and many of the products are made abroad and shipped
straight to the buyer. The U.S. Consumer Product Safety Commission
(CPSC) has said that this channel is hard to police. This report asks
whether the concern is visible in the public recall record.

> Among consumer product recalls announced by the CPSC from 2015 through
> 2025, are recalls of products **made outside the United States and
> sold only online** more likely to involve **reported injuries or
> deaths** than recalls of products that were not sold online?

The unit of analysis is one recall announcement. The exposure, outcome
and confounders were fixed in the
[proposal](https://chiver.github.io/finalproject/articles/proposal.md)
before any outcome was tabulated. Two things changed during the work,
and both are flagged where they occur: the reference group is “offline
only” (stores, dealers and other physical outlets) and not strictly
“stores”, and the hand-coded validation sample was replaced by a
browsable audit sample.

## Data provenance

| Item | Detail |
|----|----|
| Publisher | U.S. Consumer Product Safety Commission |
| Service | Recall Retrieval Web Service (SaferProducts.gov REST API) |
| Query | `https://www.saferproducts.gov/RestWebServices/Recall?format=json&RecallDateStart=2015-01-01&RecallDateEnd=2025-12-31` |
| Access | public, no API key |
| Retrieved | 2026-12-18 |
| Build script | `inst/scripts/make_cpscrecalls.R` in this package |
| Stored as | `data(cpscrecalls, package = "finalproject")` |

The API returns one JSON object per recall with nested lists for
products, injuries, retailers, importers, manufacturer countries,
hazards and remedies.
[`flatten_cpsc()`](https://chiver.github.io/finalproject/reference/flatten_cpsc.md)
pastes each list into one text field, so a recall is one row. No text is
edited at that step. This dataset is not one of the class datasets; the
proposal asked the teaching team to approve it.

``` r

data("cpscrecalls", package = "finalproject")
dim(cpscrecalls)
```

    [1] 3231   17

``` r

range(cpscrecalls$recall_date)
```

    [1] "2015-01-08" "2025-12-18"

Three fields carry the information for this analysis. They are free
text, as these examples show.

``` r

set.seed(260)
ex <- cpscrecalls[sample(nrow(cpscrecalls), 4),
                  c("recall_date", "sold_at_text", "injuries_text", "countries")]
knitr::kable(ex, row.names = FALSE,
             col.names = c("Recall date", "Sold At statement", "Injuries statement", "Made in"))
```

| Recall date | Sold At statement | Injuries statement | Made in |
|:---|:---|:---|:---|
| 2015-09-09 | Tractor Supply Company stores from February 2015 through August 2015 for about \$650. | The firm has received 22 reports of the front forks separating from the wheel, including 11 reports of minor injuries. | China |
| 2015-04-14 | Yamaha side x side dealerships nationwide from June 2014 through March 2015 for \$12,800 to \$14,600. | No reported injuries | United States |
| 2015-07-30 | Walmart stores nationwide and online at Amazon.com, EChannel.com, ToysRUs.com, Walmart.com and Wayfair.com from August 2014 through April 2015 for between \$38 and \$50. | None reported | China |
| 2025-05-01 | Santa Cruz dealers nationwide from October 2021 through January 2025 for between \$8,750 and \$13,900. | The firm has received three reports of fires, including some property damage. No injuries have been reported. | United States |

## Coding the variables

All recoding is done by documented package functions, so the steps can
be re-run when CPSC updates the database.
[`code_cpsc()`](https://chiver.github.io/finalproject/reference/code_cpsc.md)
applies them in one call.

``` r

rec <- code_cpsc(cpscrecalls)
```

| Variable | Function | Rule |
|----|----|----|
| Sales channel | [`classify_channel()`](https://chiver.github.io/finalproject/reference/classify_channel.md) | *Online* if the Sold At text names online sale, a web address or a marketplace. *Physical* if it names stores, dealers, showrooms, distributors or similar. Both gives “Omnichannel”. |
| Origin | [`classify_origin()`](https://chiver.github.io/finalproject/reference/classify_origin.md) | “United States” if every listed manufacturing country is the U.S., otherwise “Imported”. |
| Exposure | [`code_cpsc()`](https://chiver.github.io/finalproject/reference/code_cpsc.md) | Offline only (reference), Omnichannel, Domestic online-only, Cross-border online-only (imported and online only). |
| Outcome | [`parse_injuries()`](https://chiver.github.io/finalproject/reference/parse_injuries.md) | 1 if the Injuries text reports an injury, illness or death after negated phrases (“No injuries have been reported”) are removed. |
| Incidents | [`parse_injuries()`](https://chiver.github.io/finalproject/reference/parse_injuries.md) | First count of reports, incidents or complaints in the text. |
| Units | [`parse_units()`](https://chiver.github.io/finalproject/reference/parse_units.md) | First number in the units statement. |
| Product category | [`classify_product()`](https://chiver.github.io/finalproject/reference/classify_product.md) | Keywords in the recall title. The CPSC product type field is empty for 83% of recalls. |
| For children | [`code_cpsc()`](https://chiver.github.io/finalproject/reference/code_cpsc.md) | Keywords such as child, infant, toy, crib in the title. |
| Hazard type | [`classify_hazard()`](https://chiver.github.io/finalproject/reference/classify_hazard.md) | Keywords in the hazard statement. |

``` r

tab <- as.data.frame.matrix(table(Channel = rec$channel, Origin = rec$origin))
knitr::kable(tab, caption = "Recalls by sales channel (rows) and manufacturing origin (columns)")
```

|              | United States | Imported | Unknown |
|:-------------|--------------:|---------:|--------:|
| Offline only |           322 |      690 |       0 |
| Omnichannel  |           201 |     1247 |       6 |
| Online only  |            85 |      674 |       2 |
| Unknown      |             1 |        1 |       2 |

Recalls by sales channel (rows) and manufacturing origin (columns)
{.table .caption-top}

### Audit sample

The proposal planned a hand-coded validation of 100 recalls with
sensitivity and specificity. That formal validation was not completed,
so no accuracy figures are reported here. In its place, the table below
shows a random sample of 100 recalls with the raw text next to the
automated codes, so a reader can check the coding directly. Use the
search box to filter, for example by “Amazon”.

``` r

set.seed(1118)
audit <- rec[sample(nrow(rec), 100), ] |>
  transmute(Date = recall_date,
            `Sold At statement` = sold_at_text,
            Channel = channel, Origin = origin,
            `Injuries statement` = injuries_text,
            `Injury coded` = any_injury, Incidents = n_incidents)
DT::datatable(audit, rownames = FALSE, filter = "top",
              options = list(pageLength = 5, scrollX = TRUE))
```

## Descriptive statistics

``` r

ana <- rec |>
  filter(exposure != "Unknown", !is.na(any_injury), !is.na(units)) |>
  mutate(exposure = droplevels(exposure), year_c = year - 2020)
n_drop <- nrow(rec) - nrow(ana)
```

Of the 3231 recalls, 9 have no usable channel, origin, injury or units
text and are left out. The analysis set has 3222 recalls.

``` r

tab1 <- ana |>
  group_by(Exposure = exposure) |>
  summarise(
    Recalls = n(),
    `Share of recalls` = pct(n() / nrow(ana)),
    `Median units (IQR)` = sprintf("%s (%s to %s)",
      format(median(units), big.mark = ","),
      format(quantile(units, .25), big.mark = ","),
      format(quantile(units, .75), big.mark = ",")),
    `For children` = pct(mean(for_children)),
    `Any injury reported` = pct(mean(any_injury)),
    `Median incident reports` = median(n_incidents, na.rm = TRUE),
    `Any death reported` = sum(any_death),
    .groups = "drop")
knitr::kable(tab1, caption = "Characteristics of recalls by exposure group")
```

| Exposure | Recalls | Share of recalls | Median units (IQR) | For children | Any injury reported | Median incident reports | Any death reported |
|:---|---:|:---|:---|:---|:---|---:|---:|
| Offline only | 1011 | 31.4% | 5,000 (1,160 to 24,650) | 13.6% | 21.8% | 2 | 14 |
| Omnichannel | 1453 | 45.1% | 15,000 (2,700 to 84,000) | 24.6% | 32.0% | 4 | 36 |
| Domestic online-only | 85 | 2.6% | 2,800 (420 to 17,000) | 68.2% | 8.2% | 0 | 0 |
| Cross-border online-only | 673 | 20.9% | 2,500 (660 to 11,650) | 46.8% | 15.5% | 0 | 14 |

Characteristics of recalls by exposure group {.table .caption-top}

Cross-border online-only recalls are smaller (fewer units) and more
often involve children’s products than offline recalls. Omnichannel
recalls are the largest.

### Growth over time

``` r

by_year <- ana |> count(year, exposure) |>
  group_by(year) |> mutate(share = n / sum(n)) |> ungroup()
p <- ggplot(by_year, aes(year, n, fill = exposure,
                         text = paste0(exposure, "<br>", year, ": ", n, " recalls (",
                                       pct(share), ")"))) +
  geom_col() +
  scale_x_continuous(breaks = 2015:2025) +
  scale_fill_manual(values = c("#9aa5b1", "#4c78a8", "#f2cf5b", "#e45756")) +
  labs(x = NULL, y = "Recalls", fill = NULL)
w <- plotly::ggplotly(p, tooltip = "text") |>
  plotly::layout(legend = list(orientation = "h", y = -0.15))
w$sizingPolicy$knitr$figure <- FALSE   # let the chart fill the text column
w
```

Figure 1: Number of CPSC recalls per year by exposure group. Hover for
counts.

Cross-border online-only recalls rose from 15 in 2015 (4.9% of that
year’s recalls) to 204 in 2025 (48.6%). This is the clearest pattern in
the data: the recall system now handles many more products of this kind
than it did ten years ago.

### Where the products were made

``` r

ctry <- rec |>
  filter(!is.na(countries)) |>
  mutate(country = strsplit(countries, ";\\s*")) |>
  unnest(country) |>
  count(country, online_only = channel == "Online only") |>
  group_by(country) |> mutate(total = sum(n)) |> ungroup() |>
  filter(online_only) |>
  transmute(Country = country, Recalls = total, `Online-only recalls` = n,
            `Online-only share` = pct(n / total)) |>
  arrange(desc(Recalls)) |> head(10)
knitr::kable(ctry, caption = "Top 10 manufacturing countries (a recall with two countries is counted under both)")
```

| Country       | Recalls | Online-only recalls | Online-only share |
|:--------------|--------:|--------------------:|:------------------|
| China         |    1789 |                 560 | 31.3%             |
| United States |     655 |                  88 | 13.4%             |
| Taiwan        |     160 |                  14 | 8.8%              |
| Mexico        |     114 |                   2 | 1.8%              |
| Vietnam       |     111 |                  16 | 14.4%             |
| India         |      64 |                  14 | 21.9%             |
| Canada        |      60 |                  13 | 21.7%             |
| Japan         |      28 |                   3 | 10.7%             |
| Thailand      |      25 |                   2 | 8.0%              |
| Austria       |      24 |                   1 | 4.2%              |

Top 10 manufacturing countries (a recall with two countries is counted
under both) {.table .caption-top}

### Product category and hazard type

``` r

ana |> count(exposure, category) |>
  group_by(exposure) |> mutate(share = n / sum(n)) |>
  ggplot(aes(share, exposure, fill = category)) +
  geom_col() +
  scale_x_continuous(labels = scales::percent) +
  scale_fill_brewer(palette = "Set2") +
  labs(x = "Share of recalls", y = NULL, fill = NULL) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 3))
```

![](cpsc_crossborder_files/figure-html/fig-category-1.png)

Figure 2: Product category mix within each exposure group.

``` r

haz <- ana |> count(exposure, hazard) |>
  group_by(exposure) |> mutate(share = pct(n / sum(n), 0)) |> ungroup() |>
  select(-n) |> pivot_wider(names_from = exposure, values_from = share, values_fill = "0%")
knitr::kable(haz, caption = "Primary hazard type by exposure group (column percentages)")
```

| hazard | Offline only | Omnichannel | Domestic online-only | Cross-border online-only |
|:---|:---|:---|:---|:---|
| Fire/burn | 39% | 33% | 27% | 38% |
| Choking/ingestion | 10% | 14% | 51% | 14% |
| Suffocation/strangulation/entrapment | 4% | 6% | 4% | 25% |
| Fall/crash/tip-over | 29% | 24% | 7% | 15% |
| Chemical/poisoning | 2% | 3% | 7% | 1% |
| Electric shock | 2% | 3% | 1% | 1% |
| Laceration/impact | 12% | 16% | 4% | 6% |
| Other | 2% | 2% | 0% | 1% |

Primary hazard type by exposure group (column percentages) {.table
.caption-top}

Channel and product mix are strongly related. Vehicles and outdoor power
equipment are sold almost only through dealers, while children’s
products make up a large part of online-only recalls. Suffocation,
strangulation and entrapment hazards are much more common among
cross-border online-only recalls than in the other groups. Many of these
notices concern products that break a mandatory standard, such as infant
sleep products and dressers.

## Unadjusted comparison

``` r

unadj <- ana |>
  group_by(exposure) |>
  summarise(n = n(), x = sum(any_injury), .groups = "drop") |>
  rowwise() |>
  mutate(p = x / n,
         lo = prop.test(x, n, correct = FALSE)$conf.int[1],
         hi = prop.test(x, n, correct = FALSE)$conf.int[2]) |>
  ungroup()
ggplot(unadj, aes(p, exposure)) +
  geom_pointrange(aes(xmin = lo, xmax = hi), colour = "#4c78a8", linewidth = 0.9) +
  geom_text(aes(label = sprintf("%s (%d/%d)", pct(p), x, n)), vjust = -1.1, size = 3.4) +
  scale_x_continuous(labels = scales::percent, limits = c(0, 0.4)) +
  labs(x = "Recalls with a reported injury", y = NULL)
```

![](cpsc_crossborder_files/figure-html/fig-unadjusted-1.png)

Figure 3: Proportion of recalls with at least one reported injury, with
95% Wilson confidence intervals.

The answer to the main question, before adjustment, is no. An injury is
reported in 15.5% of cross-border online-only recalls, compared with
21.8% of offline-only recalls and 32.0% of omnichannel recalls.

## Adjusted models

The primary model is a logistic regression of any reported injury on
exposure, with the confounders named in the proposal: product category,
recall year, log10 of units recalled, and whether the product is for
children. Hazard type is not in the primary model because it may lie on
the causal pathway.

``` r

m0 <- glm(any_injury ~ exposure, family = binomial, data = ana)
m1 <- glm(any_injury ~ exposure + category + year_c + log10(units) + for_children,
          family = binomial, data = ana)
m2 <- update(m1, . ~ . + hazard)

tidy_or <- function(m, label) {
  ci <- confint.default(m)
  data.frame(model = label, term = names(coef(m)), or = exp(coef(m)),
             lo = exp(ci[, 1]), hi = exp(ci[, 2]), p = summary(m)$coefficients[, 4],
             row.names = NULL)
}
ors <- bind_rows(tidy_or(m0, "Unadjusted"), tidy_or(m1, "Adjusted"),
                 tidy_or(m2, "Adjusted + hazard type")) |>
  filter(grepl("^exposure", term)) |>
  mutate(term = sub("^exposure", "", term),
         model = factor(model, levels = c("Unadjusted", "Adjusted", "Adjusted + hazard type")))
```

``` r

ggplot(ors, aes(or, term, colour = model)) +
  geom_vline(xintercept = 1, linetype = 2, colour = "grey50") +
  geom_pointrange(aes(xmin = lo, xmax = hi), position = position_dodge(width = 0.6)) +
  scale_x_log10(breaks = c(0.25, 0.5, 1, 2)) +
  scale_colour_manual(values = c("#9aa5b1", "#4c78a8", "#e45756")) +
  labs(x = "Odds ratio (log scale)", y = NULL, colour = NULL) +
  theme(legend.position = "bottom")
```

![](cpsc_crossborder_files/figure-html/fig-forest-1.png)

Figure 4: Odds ratios for any reported injury, compared with
offline-only recalls. Bars are 95% Wald confidence intervals.

``` r

ors |> transmute(Model = model, `Exposure (vs. offline only)` = term,
                 `Odds ratio` = sprintf("%.2f", or),
                 `95% CI` = sprintf("%.2f to %.2f", lo, hi),
                 `p` = format.pval(p, digits = 2, eps = 0.001)) |>
  knitr::kable()
```

| Model | Exposure (vs. offline only) | Odds ratio | 95% CI | p |
|:---|:---|:---|:---|:---|
| Unadjusted | Omnichannel | 1.69 | 1.41 to 2.04 | \<0.001 |
| Unadjusted | Domestic online-only | 0.32 | 0.15 to 0.71 | 0.0049 |
| Unadjusted | Cross-border online-only | 0.66 | 0.51 to 0.85 | 0.0014 |
| Adjusted | Omnichannel | 1.34 | 1.09 to 1.66 | 0.0064 |
| Adjusted | Domestic online-only | 0.51 | 0.22 to 1.17 | 0.1135 |
| Adjusted | Cross-border online-only | 0.84 | 0.62 to 1.14 | 0.2634 |
| Adjusted + hazard type | Omnichannel | 1.11 | 0.89 to 1.39 | 0.3629 |
| Adjusted + hazard type | Domestic online-only | 0.70 | 0.29 to 1.68 | 0.4243 |
| Adjusted + hazard type | Cross-border online-only | 0.90 | 0.65 to 1.24 | 0.5132 |

Full coefficients of the primary model:

``` r

tidy_or(m1, "Adjusted") |> filter(term != "(Intercept)") |>
  transmute(Term = term, `Odds ratio` = sprintf("%.2f", or),
            `95% CI` = sprintf("%.2f to %.2f", lo, hi),
            p = format.pval(p, digits = 2, eps = 0.001)) |>
  knitr::kable()
```

| Term                               | Odds ratio | 95% CI       | p       |
|:-----------------------------------|:-----------|:-------------|:--------|
| exposureOmnichannel                | 1.34       | 1.09 to 1.66 | 0.0064  |
| exposureDomestic online-only       | 0.51       | 0.22 to 1.17 | 0.1135  |
| exposureCross-border online-only   | 0.84       | 0.62 to 1.14 | 0.2634  |
| categoryChildren’s products & toys | 0.98       | 0.50 to 1.89 | 0.9438  |
| categoryFurniture                  | 1.67       | 1.12 to 2.51 | 0.0120  |
| categoryAppliances & electrical    | 0.74       | 0.51 to 1.09 | 0.1326  |
| categoryClothing & textiles        | 0.90       | 0.47 to 1.71 | 0.7440  |
| categoryVehicles & outdoor power   | 0.83       | 0.56 to 1.24 | 0.3619  |
| categoryOther                      | 0.79       | 0.56 to 1.13 | 0.1998  |
| year_c                             | 1.02       | 0.99 to 1.05 | 0.1837  |
| log10(units)                       | 1.93       | 1.76 to 2.12 | \<0.001 |
| for_childrenTRUE                   | 0.32       | 0.17 to 0.61 | \<0.001 |

The unadjusted odds ratio for cross-border online-only recalls is 0.66
(95% CI 0.51 to 0.85). After adjustment it is 0.84 (95% CI 0.62 to
1.14). Most of the unadjusted gap is explained by the confounders,
mainly the number of units: each tenfold increase in units recalled
multiplies the odds of a reported injury by 1.93 (95% CI 1.76 to 2.12).
Recalls of children’s products are less likely to report an injury, 0.32
(95% CI 0.17 to 0.61). Omnichannel recalls keep higher odds of a
reported injury than offline-only recalls, 1.34 (95% CI 1.09 to 1.66).

### Incident counts

The proposal planned a negative binomial model for the number of
incident reports with log(units) as an offset. An offset assumes that
reports grow in proportion to units. In these data reports per unit
range from 0 to 14.8, the offset model did not converge, and its
intervals were not usable. The model below therefore enters log10(units)
as a covariate, which lets the data estimate how reports scale with
units.

``` r

cnt <- ana |> filter(!is.na(n_incidents))
nb <- MASS::glm.nb(n_incidents ~ exposure + category + year_c + for_children + log10(units),
                   data = cnt, control = glm.control(maxit = 200))
ci <- confint.default(nb)
keep <- grepl("^exposure|units", names(coef(nb)))
data.frame(Term = sub("^exposure", "", names(coef(nb))),
           `Rate ratio` = sprintf("%.2f", exp(coef(nb))),
           `95% CI` = sprintf("%.2f to %.2f", exp(ci[, 1]), exp(ci[, 2])),
           check.names = FALSE)[keep, ] |>
  knitr::kable(row.names = FALSE,
               caption = "Rate ratios for the number of incident reports (negative binomial model); exposure groups are compared with offline-only recalls")
```

| Term                     | Rate ratio | 95% CI       |
|:-------------------------|:-----------|:-------------|
| Omnichannel              | 1.06       | 0.88 to 1.29 |
| Domestic online-only     | 1.31       | 0.78 to 2.18 |
| Cross-border online-only | 0.59       | 0.46 to 0.76 |
| log10(units)             | 2.62       | 2.42 to 2.84 |

Rate ratios for the number of incident reports (negative binomial
model); exposure groups are compared with offline-only recalls {.table
.caption-top}

1258 of the 3180 recalls with a readable count report no incidents at
all. That share is 65% for cross-border online-only recalls and 36% for
offline-only recalls. Given the same product category, year and number
of units, a cross-border online-only recall has 0.59 (95% CI 0.46 to
0.76) times the number of incident reports of an offline-only recall.

### Sensitivity analyses

``` r

f <- any_injury ~ exposure + category + year_c + log10(units) + for_children
all_lv <- rec |> filter(!is.na(any_injury), !is.na(units)) |>
  mutate(year_c = year - 2020)
sens <- list(
  "Primary model" = m1,
  "Excluding micromobility & batteries" =
    glm(f, binomial, data = filter(ana, category != "Micromobility & batteries")),
  "Recall years 2019-2025" = glm(f, binomial, data = filter(ana, year >= 2019)),
  "Recall years 2015-2018" = glm(f, binomial, data = filter(ana, year <= 2018)),
  "U.S.-only recalls (no joint recall)" = glm(f, binomial, data = filter(ana, !joint_recall))
)
bind_rows(lapply(names(sens), function(k) tidy_or(sens[[k]], k))) |>
  filter(term == "exposureCross-border online-only") |>
  transmute(Analysis = model, `Odds ratio, cross-border online-only` = sprintf("%.2f", or),
            `95% CI` = sprintf("%.2f to %.2f", lo, hi)) |>
  knitr::kable()
```

| Analysis | Odds ratio, cross-border online-only | 95% CI |
|:---|:---|:---|
| Primary model | 0.84 | 0.62 to 1.14 |
| Excluding micromobility & batteries | 0.78 | 0.56 to 1.08 |
| Recall years 2019-2025 | 0.82 | 0.57 to 1.19 |
| Recall years 2015-2018 | 1.24 | 0.69 to 2.25 |
| U.S.-only recalls (no joint recall) | 0.74 | 0.52 to 1.05 |

The proposal also planned to keep missing exposure as its own category.
Only 6 recalls have an unknown exposure, which is too few to model, so
that analysis is not shown.

## Findings

1.  **The recall record does not show more reported injuries for
    cross-border online-only products.** The share of recalls with a
    reported injury is lower for this group than for offline-only
    recalls (15.5% against 21.8%). After adjustment for product
    category, year, units and children’s products the odds ratio is 0.84
    (95% CI 0.62 to 1.14), and the confidence interval includes 1. The
    sensitivity analyses also give confidence intervals that include 1;
    the estimate is above 1 only for 2015-2018, when there were few
    recalls of this kind.
2.  **The number of such recalls has grown sharply**, from 15 in 2015 to
    204 in 2025, when they were 48.6% of all recalls in the analysis
    set.
3.  **These recalls look different in kind.** They cover fewer units,
    involve children’s products more often, and more often cite
    suffocation, strangulation or entrapment hazards. This fits recalls
    that are triggered by a product failing a mandatory standard and not
    by a pile of injury reports.
4.  **Scale predicts reported injuries.** The number of units recalled
    is the strongest predictor of a reported injury in the model.
    Products sold through both stores and online have the most units and
    the highest share of recalls with injuries.

## Limitations

- **Recalls are a selected sample.** A recall needs a firm that
  cooperates. Foreign online sellers often do not, and CPSC then issues
  a unilateral warning, which is not in this database. Hazardous
  cross-border products are therefore probably under-represented, and
  the result above does not mean these products are safer.
- **Injury reports depend on how complaints reach the firm and CPSC.** A
  product sold for a short time by a small seller has fewer users and
  weaker complaint channels than a product sold for years in national
  stores. Lower reported injury can reflect lower exposure and weaker
  reporting, not lower risk per use. Units recalled only partly adjusts
  for this.
- **The exposure and outcome come from text rules.** The rules were not
  validated against hand coding, so misclassification is not measured.
  The audit sample above is provided so readers can judge it. “Offline
  only” includes dealers, distributors and giveaways as well as stores.
- **Product category and hazard type are keyword-based** because the
  CPSC type fields are almost always empty.
- **Origin is the manufacturing country, not the seller’s location.** A
  product made in China and sold online by a U.S. brand is counted as
  cross-border online-only.
- **The estimates are associations.** Recalls are not a random sample of
  products, and there is no denominator of products sold by channel.

## Reproducibility

``` r

sessionInfo()
```

    R version 4.6.2 (2026-10-29)
    Platform: aarch64-apple-darwin23
    Running under: macOS Tahoe 26.6

    Matrix products: default
    BLAS:   /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRblas.0.dylib
    LAPACK: /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.1

    locale:
    [1] en_US/en_US/en_US/C/en_US/en_US

    time zone: America/New_York
    tzcode source: internal

    attached base packages:
    [1] stats     graphics  grDevices utils     datasets  methods   base

    other attached packages:
    [1] ggplot2_4.0.4      tidyr_1.3.2        dplyr_1.2.1        finalproject_1.0.0

    loaded via a namespace (and not attached):
     [1] gtable_0.3.6        jsonlite_2.0.0      compiler_4.6.2
     [4] tidyselect_1.2.1    jquerylib_0.1.4     scales_1.4.0
     [7] yaml_2.3.12         fastmap_1.2.0       R6_2.6.1
    [10] labeling_0.4.3      generics_0.1.4      knitr_1.52
    [13] MASS_7.3-66         htmlwidgets_1.6.4   tibble_3.3.1
    [16] bslib_0.12.0        pillar_1.11.1       RColorBrewer_1.1-3
    [19] rlang_1.3.0         DT_0.34.0           cachem_1.1.0
    [22] xfun_0.62           sass_0.5.0          S7_1.0.0
    [25] otel_0.3.0          viridisLite_0.4.3   plotly_4.12.1
    [28] cli_3.6.6           withr_3.0.3         magrittr_2.0.5
    [31] crosstalk_1.2.2     digest_0.6.39       grid_4.6.2
    [34] lifecycle_1.0.5     vctrs_0.7.3         data.table_1.18.6.1
    [37] evaluate_1.0.5      glue_1.8.1          farver_2.1.2
    [40] httr_1.4.9          rmarkdown_2.32      purrr_1.2.2
    [43] tools_4.6.2         pkgconfig_2.0.3     htmltools_0.5.9    
