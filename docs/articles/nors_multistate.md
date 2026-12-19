# Foodborne outbreaks and supply-chain reach: multistate vs single-state outbreaks in CDC NORS

## Investigative objectives

The first vignette of this project looks at consumer products that reach
U.S. buyers through long, cross-border supply chains. This vignette asks
a parallel question about food, using a dataset from class.

A foodborne outbreak whose cases are exposed in several states almost
always involves a commercially distributed product, such as packaged
food or produce shipped across state lines (and often imported). An
outbreak confined to one state is more often tied to a single kitchen,
event or local supplier. Multistate status is therefore a rough marker
of the *reach* of the supply chain behind an outbreak.

> **Question.** Among foodborne outbreaks reported to the CDC National
> Outbreak Reporting System (NORS), are **multistate outbreaks**
> (exposure) associated with a **higher proportion of ill persons
> hospitalized** (outcome) than single-state outbreaks?

- **Unit of analysis:** one outbreak.
- **Population:** all NORS outbreaks whose primary mode of transmission
  is food.
- **Exposure:** multistate vs single-state.
- **Outcome:** hospitalized persons divided by ill persons with known
  hospitalization status.
- **Confounders chosen in the proposal, before looking at the data:**
  etiology, calendar period and IFSAC food category.

## Data provenance

The data come from the CDC NORS public dashboard dataset, served through
the CDC Socrata API at
`https://data.cdc.gov/api/v3/views/5xkq-dg7x/query.json`. The BST260
course template package stores a snapshot of the API response as the
object `waterborne`, and this package keeps that snapshot unchanged in
`data/waterborne.rda`. Despite its name, the object covers all modes of
transmission, not only water.

``` r

data("waterborne", package = "finalproject")
n_records <- length(waterborne)
created <- unique(substr(vapply(waterborne, function(r) r[[":created_at"]], ""), 1, 10))
fields <- sort(table(unlist(lapply(waterborne, names))), decreasing = TRUE)
```

- **Form:** an R list with 66,713 elements, one per outbreak. Each
  element is a named list of character strings. A field that is empty
  for an outbreak is absent from that element, so the records have
  different lengths.
- **Snapshot date:** every record has the Socrata row-creation stamp
  2024-12-20 (`:created_at`), which is the date CDC last loaded the
  table before the snapshot was taken.
- **Reporting:** state, local and territorial health departments report
  outbreaks to NORS voluntarily. CDC reports multistate outbreaks
  itself. Foodborne outbreak records in this file start in 1998; NORS
  replaced the earlier electronic foodborne system (eFORS) in 2009.

The variables used here are:

| Variable | Meaning |
|----|----|
| `year`, `month` | Year and month of first illness onset |
| `state` | Reporting state or territory; the value `Multistate` marks outbreaks with exposure in more than one state |
| `primary_mode` | Primary mode of transmission (Food, Water, Person-to-person, Animal contact, …) |
| `etiology`, `etiology_status` | Agent(s), and whether each is confirmed or suspected; several agents are separated by `;` |
| `illnesses` | Estimated number of primary cases |
| `hospitalizations` | Number of cases hospitalized |
| `info_on_hospitalizations` | Number of cases for whom hospitalization status is known |
| `deaths`, `info_on_deaths` | Deaths, and number of cases with known survival status |
| `ifsac_category` | Food category from the Interagency Food Safety Analytics Collaboration scheme, assigned only when a single food was implicated |

The table below shows how often each field is present in the raw list.

``` r

field_tab <- data.frame(field = names(fields), records = as.integer(fields))
field_tab <- field_tab[!grepl("^:", field_tab$field), ]
field_tab$share <- pct(field_tab$records / n_records)
knitr::kable(field_tab, row.names = FALSE, format.args = list(big.mark = ","),
             col.names = c("Field", "Records with a value", "Share of all records"))
```

| Field                        | Records with a value | Share of all records |
|:-----------------------------|---------------------:|:---------------------|
| illnesses                    |               66,713 | 100.0%               |
| month                        |               66,713 | 100.0%               |
| primary_mode                 |               66,713 | 100.0%               |
| state                        |               66,713 | 100.0%               |
| year                         |               66,713 | 100.0%               |
| setting                      |               60,804 | 91.1%                |
| deaths                       |               58,785 | 88.1%                |
| info_on_hospitalizations     |               58,480 | 87.7%                |
| info_on_deaths               |               58,463 | 87.6%                |
| hospitalizations             |               58,155 | 87.2%                |
| etiology                     |               50,375 | 75.5%                |
| etiology_status              |               50,375 | 75.5%                |
| serotype_or_genotype         |               16,470 | 24.7%                |
| food_vehicle                 |               12,446 | 18.7%                |
| ifsac_category               |               12,005 | 18.0%                |
| water_exposure               |                3,106 | 4.7%                 |
| food_contaminated_ingredient |                2,750 | 4.1%                 |
| water_type                   |                2,730 | 4.1%                 |
| animal_type                  |                  587 | 0.9%                 |

## Data engineering

The package function
[`tidy_waterborne()`](https://chiver.github.io/finalproject/reference/tidy_waterborne.md)
turns the list into one data frame. It fills absent fields with `NA`,
converts counts to numbers, builds a `Date` from year and month, flags
multistate outbreaks, maps states to Census regions with
[`datasets::state.region`](https://rdrr.io/r/datasets/state.html) (the
District of Columbia is placed in the South), and groups the several
hundred etiology strings into a few classes with
[`etiology_group()`](https://chiver.github.io/finalproject/reference/etiology_group.md).

``` r

nors <- tidy_waterborne(waterborne)
dim(nors)
```

    [1] 66713    23

``` r

table(nors$primary_mode, ifelse(nors$multistate, "Multistate", "Single-state"))
```

                                                        Multistate Single-state
      Animal contact                                           200          455
      Environmental contamination other than food/water          8          124
      Food                                                     778        23951
      Indeterminate/unknown                                     51         5626
      Person-to-person                                          29        32385
      Water                                                      3         3103

**How multistate is coded.** The proposal said I would confirm this
while tidying. The `state` field has 58 distinct values: the 50 states,
the District of Columbia, a few territories and freely associated
states, and the literal value `Multistate`. There is no list of the
states involved, so the exposure is binary and the *number* of states
cannot be used.

``` r

food <- nors |>
  filter(primary_mode == "Food") |>
  mutate(
    exposure = factor(ifelse(multistate, "Multistate", "Single-state"),
                      levels = c("Single-state", "Multistate")),
    period = cut(year, breaks = c(1997, 2008, 2015, 2023),
                 labels = c("1998-2008", "2009-2015", "2016-2023")),
    ifsac = case_when(
      is.na(ifsac_category) | ifsac_category == "N/A" ~ "Not classified",
      ifsac_category == "Multiple" ~ "Multiple",
      TRUE ~ ifsac_category),
    hosp_known = !is.na(hospitalizations) & !is.na(info_on_hospitalizations) &
      info_on_hospitalizations > 0 & hospitalizations <= info_on_hospitalizations,
    den = ifelse(hosp_known, info_on_hospitalizations, NA),
    hosp_prop = hospitalizations / den
  )
big_ifsac <- names(which(table(food$ifsac) >= 200))
food <- food |>
  mutate(ifsac_grp = ifelse(ifsac %in% big_ifsac, ifsac, "Other single category"),
         ifsac_grp = relevel(factor(ifsac_grp), ref = "Not classified"))
n_food <- nrow(food)
n_multi <- sum(food$multistate)
yr_range <- range(food$year)
```

There are 24,729 foodborne outbreaks from 1998 to 2023, of which 778
(3.1%) are multistate.

**Denominator for the outcome.** The proposal planned to use `illnesses`
as the number of trials. While tidying I found that NORS also records
`info_on_hospitalizations`, the number of cases whose hospitalization
status is actually known. That is the correct denominator, because cases
with unknown status are neither hospitalized nor not hospitalized. The
primary analysis therefore uses
`hospitalizations / info_on_hospitalizations` for outbreaks where that
denominator is positive. A sensitivity model with `illnesses` as trials,
as originally proposed, is reported below.

Calendar time is grouped into three periods instead of decades, split at
the 2009 switch from eFORS to NORS. IFSAC categories with fewer than 200
outbreaks are pooled, and outbreaks with no category are kept as their
own level so they are not dropped.

## Descriptive statistics

### Outbreaks by exposure

``` r

iqr_txt <- function(x) {
  q <- quantile(x, c(.5, .25, .75), na.rm = TRUE)
  sprintf("%s (%s-%s)", format(q[1]), format(q[2]), format(q[3]))
}
tab1 <- food |>
  group_by(exposure) |>
  summarise(
    Outbreaks = num(n()),
    `Total illnesses` = num(sum(illnesses, na.rm = TRUE)),
    `Illnesses per outbreak, median (IQR)` = iqr_txt(illnesses),
    `Hospitalization status usable` = sprintf("%s (%s)", num(sum(hosp_known)), pct(mean(hosp_known))),
    `Hospitalized / cases with known status` = sprintf(
      "%s / %s", num(sum(hospitalizations[hosp_known])), num(sum(den, na.rm = TRUE))),
    `Pooled proportion hospitalized` = pct(sum(hospitalizations[hosp_known]) / sum(den, na.rm = TRUE)),
    `Outbreak-level proportion, median (IQR)` = {
      q <- quantile(hosp_prop, c(.5, .25, .75), na.rm = TRUE)
      sprintf("%s (%s-%s)", pct(q[1]), pct(q[2]), pct(q[3]))
    },
    `Outbreaks with at least one death` = sprintf(
      "%s (%s)", sum(deaths > 0, na.rm = TRUE), pct(mean(deaths > 0, na.rm = TRUE))),
    `Total deaths` = num(sum(deaths, na.rm = TRUE)),
    .groups = "drop")
tab1_long <- as.data.frame(t(tab1[, -1]))
names(tab1_long) <- as.character(tab1$exposure)
knitr::kable(tab1_long)
```

|  | Single-state | Multistate |
|:---|:---|:---|
| Outbreaks | 23,951 | 778 |
| Total illnesses | 424,029 | 43,761 |
| Illnesses per outbreak, median (IQR) | 7 (3-18) | 21 (10-47.75) |
| Hospitalization status usable | 19,280 (80.5%) | 685 (88.0%) |
| Hospitalized / cases with known status | 13,581 / 301,447 | 8,619 / 29,520 |
| Pooled proportion hospitalized | 4.5% | 29.2% |
| Outbreak-level proportion, median (IQR) | 0.0% (0.0%-0.9%) | 33.3% (19.5%-51.9%) |
| Outbreaks with at least one death | 186 (0.9%) | 113 (16.3%) |
| Total deaths | 259 | 277 |

``` r

pooled <- food |> filter(hosp_known) |> group_by(exposure) |>
  summarise(p = sum(hospitalizations) / sum(den), .groups = "drop")
p_single <- pooled$p[pooled$exposure == "Single-state"]
p_multi <- pooled$p[pooled$exposure == "Multistate"]
med_ill <- tapply(food$illnesses, food$exposure, median, na.rm = TRUE)
```

Multistate outbreaks are larger (median 21 illnesses, against 7 for
single-state outbreaks). Pooled over outbreaks, 29.2% of multistate
cases with known status were hospitalized, against 4.5% of single-state
cases.

### Missing hospitalization information

``` r

miss_year <- food |>
  group_by(year, exposure) |>
  summarise(n = n(), usable = mean(hosp_known), .groups = "drop")
ggplot(miss_year, aes(year, usable, colour = exposure)) +
  geom_line() + geom_point(aes(size = n), alpha = .6) +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  scale_colour_manual(values = c("Single-state" = "#4477AA", "Multistate" = "#EE6677")) +
  labs(x = "Year of first illness", y = "Outbreaks with usable hospitalization data",
       colour = NULL, size = "Outbreaks",
       title = "Share of foodborne outbreaks that can enter the model, by year")
```

![](nors_multistate_files/figure-html/missing-1.png)

``` r

miss_tab <- food |>
  group_by(period, exposure) |>
  summarise(Outbreaks = n(), Usable = sum(hosp_known),
            `Share usable` = pct(mean(hosp_known)), .groups = "drop")
knitr::kable(miss_tab, format.args = list(big.mark = ","))
```

| period    | exposure     | Outbreaks | Usable | Share usable |
|:----------|:-------------|----------:|-------:|:-------------|
| 1998-2008 | Single-state |    13,192 |  9,336 | 70.8%        |
| 1998-2008 | Multistate   |       179 |    132 | 73.7%        |
| 2009-2015 | Single-state |     5,589 |  5,195 | 93.0%        |
| 2009-2015 | Multistate   |       191 |    145 | 75.9%        |
| 2016-2023 | Single-state |     5,170 |  4,749 | 91.9%        |
| 2016-2023 | Multistate   |       408 |    408 | 100.0%       |

``` r

n_model <- sum(food$hosp_known)
n_excl <- n_food - n_model
usable_by <- tapply(food$hosp_known, food$exposure, mean)
```

4,764 of the 24,729 foodborne outbreaks (19.3%) have no usable
hospitalization information and are excluded from the models. The usable
share is 80.5% for single-state and 88.0% for multistate outbreaks.

### Time trend

``` r

trend <- food |>
  group_by(year) |>
  summarise(`All foodborne outbreaks` = n(),
            `Multistate outbreaks` = sum(multistate),
            `Multistate share (%)` = 100 * mean(multistate), .groups = "drop") |>
  pivot_longer(-year)
ggplot(trend, aes(year, value)) +
  geom_line(colour = "#4477AA") + geom_point(colour = "#4477AA", size = 1) +
  facet_wrap(~name, ncol = 1, scales = "free_y") +
  labs(x = "Year of first illness", y = NULL,
       title = "Foodborne outbreaks reported to NORS, 1998-2023")
```

![](nors_multistate_files/figure-html/trend-1.png)

``` r

share_first <- mean(food$multistate[food$period == "1998-2008"])
share_last <- mean(food$multistate[food$period == "2016-2023"])
```

Total reported outbreaks fell over the period, with a sharp drop in
2020, while the number of multistate outbreaks rose. Multistate
outbreaks were 1.3% of foodborne outbreaks in 1998-2008 and 7.3% in
2016-2023.

### Etiology, period and food category

``` r

cov_tab <- function(v, label) {
  food |>
    group_by(level = as.character(.data[[v]]), exposure) |>
    summarise(n = n(), .groups = "drop") |>
    pivot_wider(names_from = exposure, values_from = n, values_fill = 0) |>
    mutate(variable = label,
           `Multistate share` = pct(Multistate / (Multistate + `Single-state`))) |>
    arrange(desc(Multistate + `Single-state`)) |>
    select(variable, level, `Single-state`, Multistate, `Multistate share`)
}
knitr::kable(bind_rows(cov_tab("period", "Period"),
                       cov_tab("etiology_group", "Etiology group"),
                       cov_tab("ifsac_grp", "IFSAC category")),
             format.args = list(big.mark = ","))
```

| variable | level | Single-state | Multistate | Multistate share |
|:---|:---|---:|---:|:---|
| Period | 1998-2008 | 13,192 | 179 | 1.3% |
| Period | 2009-2015 | 5,589 | 191 | 3.3% |
| Period | 2016-2023 | 5,170 | 408 | 7.3% |
| Etiology group | Unknown | 7,714 | 6 | 0.1% |
| Etiology group | Norovirus | 7,061 | 18 | 0.3% |
| Etiology group | Salmonella | 2,931 | 420 | 12.5% |
| Etiology group | Other bacterial | 1,869 | 23 | 1.2% |
| Etiology group | Chemical/toxin | 1,194 | 7 | 0.6% |
| Etiology group | Clostridium | 1,005 | 2 | 0.2% |
| Etiology group | STEC | 548 | 181 | 24.8% |
| Etiology group | Campylobacter | 600 | 9 | 1.5% |
| Etiology group | Multiple agents | 452 | 1 | 0.2% |
| Etiology group | Parasitic | 255 | 13 | 4.9% |
| Etiology group | Other viral | 244 | 8 | 3.2% |
| Etiology group | Listeria | 52 | 90 | 63.4% |
| Etiology group | Other | 26 | 0 | 0.0% |
| IFSAC category | Not classified | 12,804 | 220 | 1.7% |
| IFSAC category | Multiple | 5,871 | 68 | 1.1% |
| IFSAC category | Fish | 1,052 | 15 | 1.4% |
| IFSAC category | Other single category | 751 | 123 | 14.1% |
| IFSAC category | Beef | 683 | 67 | 8.9% |
| IFSAC category | Chicken | 585 | 35 | 5.6% |
| IFSAC category | Mollusks | 449 | 32 | 6.7% |
| IFSAC category | Dairy | 364 | 34 | 8.5% |
| IFSAC category | Pork | 358 | 12 | 3.2% |
| IFSAC category | Fruits | 218 | 69 | 24.0% |
| IFSAC category | Vegetable Row Crops | 208 | 76 | 26.8% |
| IFSAC category | Turkey | 205 | 12 | 5.5% |
| IFSAC category | Grains-beans | 207 | 7 | 3.3% |
| IFSAC category | Eggs | 196 | 8 | 3.9% |

``` r

eti_multi <- food |> filter(multistate) |> count(etiology_group, sort = TRUE)
top_eti_share <- sum(eti_multi$n[eti_multi$etiology_group %in% c("Salmonella", "STEC", "Listeria")]) / n_multi
noro_single <- mean(food$etiology_group[!food$multistate] == "Norovirus")
noro_multi <- mean(food$etiology_group[food$multistate] == "Norovirus")
```

The two groups of outbreaks involve different agents. *Salmonella*, STEC
and *Listeria* account for 88.8% of multistate outbreaks. Norovirus,
which rarely leads to hospitalization, accounts for 29.5% of
single-state outbreaks and 2.3% of multistate outbreaks. Etiology is
therefore a strong candidate confounder (or, as discussed in the
limitations, part of how multistate outbreaks get detected).

The table below is interactive. It gives counts and the pooled
proportion hospitalized for each etiology group and exposure level, and
can be sorted and searched.

``` r

dt_tab <- food |>
  group_by(`Etiology group` = etiology_group, Exposure = exposure) |>
  summarise(Outbreaks = n(),
            Illnesses = sum(illnesses, na.rm = TRUE),
            `Outbreaks with usable hospitalization data` = sum(hosp_known),
            Hospitalized = sum(hospitalizations[hosp_known]),
            `Cases with known status` = sum(den, na.rm = TRUE),
            Deaths = sum(deaths, na.rm = TRUE), .groups = "drop") |>
  mutate(`Pooled % hospitalized` = round(100 * Hospitalized / `Cases with known status`, 1))
DT::datatable(dt_tab, rownames = FALSE, filter = "top",
              options = list(pageLength = 10, order = list(list(2, "desc"))))
```

### Observed and expected outbreak counts by region and food category

Following the class stubs, this compares the regional distribution of
single-state outbreaks across the most common single-food IFSAC
categories. Expected counts come from the independence model of a
chi-squared test.

``` r

top_cats <- food |>
  filter(!multistate, !is.na(region), !ifsac %in% c("Not classified", "Multiple", "Other")) |>
  count(ifsac, sort = TRUE) |> head(8) |> pull(ifsac)
ri <- food |> filter(!multistate, !is.na(region), ifsac %in% top_cats)
obs <- table(Region = droplevels(ri$region), IFSAC = ri$ifsac)
chi <- chisq.test(obs)
oe <- as.data.frame(obs / chi$expected, responseName = "ratio")
oe$observed <- as.vector(obs)
ggplot(oe, aes(IFSAC, Region, fill = ratio)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%d\n(%.2f)", observed, ratio)), size = 3) +
  scale_fill_gradient2(low = "#4477AA", mid = "white", high = "#EE6677", midpoint = 1,
                       name = "Observed /\nexpected") +
  labs(x = NULL, y = NULL,
       title = "Single-state foodborne outbreaks: observed count (observed/expected)") +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))
```

![](nors_multistate_files/figure-html/region-ifsac-1.png)

``` r

chi_txt <- sprintf("X-squared = %.0f on %d degrees of freedom", chi$statistic, chi$parameter)
oe_max <- oe[which.max(oe$ratio), ]
```

Food categories are not spread evenly over regions (X-squared = 412 on
21 degrees of freedom, p \<1e-04). The largest excess is Fruits in the
North Central, with 1.8 times the expected count. Fish and mollusk
outbreaks are concentrated in the West and under-represented in the
North Central region. These patterns probably reflect regional diets and
fisheries, and also differences in how thoroughly states investigate and
report outbreaks.

### Map

The proposal planned a `leaflet` map. NORS gives only the reporting
state, not a point location, so a state choropleth is the honest
display, and it is drawn here with `plotly` instead. Hover over a state
for its counts. Multistate outbreaks have no state and are not on the
map.

``` r

state_tab <- food |>
  filter(state %in% state.name) |>
  group_by(state) |>
  summarise(outbreaks = n(), illnesses = sum(illnesses, na.rm = TRUE),
            hosp = sum(hospitalizations[hosp_known]), den = sum(den, na.rm = TRUE),
            .groups = "drop") |>
  mutate(abb = state.abb[match(state, state.name)],
         hover = sprintf("%s<br>%s outbreaks<br>%s illnesses<br>%.1f%% hospitalized",
                         state, format(outbreaks, big.mark = ","),
                         format(illnesses, big.mark = ","), 100 * hosp / den))
plotly::plot_ly(state_tab, type = "choropleth", locationmode = "USA-states",
                locations = ~abb, z = ~outbreaks, text = ~hover, hoverinfo = "text",
                colors = "Blues", colorbar = list(title = "Outbreaks")) |>
  plotly::layout(geo = list(scope = "usa"),
                 title = "Single-state foodborne outbreaks reported to NORS, 1998-2023")
```

Counts are not adjusted for population, and they depend heavily on each
state’s capacity to investigate outbreaks, so the map shows reporting as
much as it shows risk.

## Models

The outcome is the number hospitalized out of the number of cases with
known status in each outbreak, modeled with a logistic (binomial) GLM.
Outbreak-level proportions vary far more than a binomial model allows,
so standard errors come from the quasi-binomial version of each model,
which estimates a dispersion parameter and leaves the odds ratios
unchanged. Confidence intervals are Wald intervals on the log-odds
scale.

``` r

md <- food |> filter(hosp_known) |>
  mutate(etiology_group = droplevels(etiology_group))

f0 <- cbind(hospitalizations, den - hospitalizations) ~ exposure
f1 <- update(f0, . ~ . + etiology_group + period + ifsac_grp)

m0_bin <- glm(f0, family = binomial, data = md)
m0 <- glm(f0, family = quasibinomial, data = md)
m1_bin <- glm(f1, family = binomial, data = md)
m1 <- glm(f1, family = quasibinomial, data = md)

or_row <- function(m, label, term = "exposureMultistate") {
  s <- summary(m)
  est <- s$coefficients[term, 1]; se <- s$coefficients[term, 2]
  data.frame(Model = label, Outbreaks = nobs(m),
             OR = exp(est), lo = exp(est - 1.96 * se), hi = exp(est + 1.96 * se),
             p = s$coefficients[term, 4], Dispersion = s$dispersion)
}

# Sensitivity 1: illnesses as trials, as written in the proposal
ms <- food |> filter(!is.na(hospitalizations), illnesses > 0, hospitalizations <= illnesses) |>
  mutate(etiology_group = droplevels(etiology_group))
m_ill <- glm(cbind(hospitalizations, illnesses - hospitalizations) ~ exposure +
               etiology_group + period + ifsac_grp, family = quasibinomial, data = ms)
# Sensitivity 2: NORS era only
m_nors <- glm(f1, family = quasibinomial, data = filter(md, year >= 2009))
# Sensitivity 3: within the agents that PulseNet tracks
m_sal <- glm(update(f0, . ~ . + period + ifsac_grp), family = quasibinomial,
             data = filter(md, etiology_group == "Salmonella"))
m_stec <- glm(update(f0, . ~ . + period + ifsac_grp), family = quasibinomial,
              data = filter(md, etiology_group == "STEC"))

res <- bind_rows(
  or_row(m0_bin, "Unadjusted, binomial"),
  or_row(m0, "Unadjusted, quasi-binomial"),
  or_row(m1_bin, "Adjusted, binomial"),
  or_row(m1, "Adjusted, quasi-binomial (primary)"),
  or_row(m_ill, "Sensitivity: adjusted, illnesses as trials"),
  or_row(m_nors, "Sensitivity: adjusted, 2009-2023 only"),
  or_row(m_sal, "Sensitivity: Salmonella outbreaks only"),
  or_row(m_stec, "Sensitivity: STEC outbreaks only"))
res_show <- res |>
  transmute(Model, Outbreaks = num(Outbreaks),
            `OR, multistate vs single-state` = sprintf("%.2f", OR),
            `95% CI` = sprintf("%.2f to %.2f", lo, hi),
            `p-value` = format.pval(p, digits = 2, eps = 1e-4),
            Dispersion = sprintf("%.1f", Dispersion))
knitr::kable(res_show, row.names = FALSE)
```

| Model | Outbreaks | OR, multistate vs single-state | 95% CI | p-value | Dispersion |
|:---|:---|:---|:---|:---|:---|
| Unadjusted, binomial | 19,965 | 8.74 | 8.48 to 9.01 | \<1e-04 | 1.0 |
| Unadjusted, quasi-binomial | 19,965 | 8.74 | 8.15 to 9.38 | \<1e-04 | 5.4 |
| Adjusted, binomial | 19,965 | 2.29 | 2.19 to 2.39 | \<1e-04 | 1.0 |
| Adjusted, quasi-binomial (primary) | 19,965 | 2.29 | 2.09 to 2.50 | \<1e-04 | 4.3 |
| Sensitivity: adjusted, illnesses as trials | 20,989 | 1.94 | 1.78 to 2.12 | \<1e-04 | 4.4 |
| Sensitivity: adjusted, 2009-2023 only | 10,497 | 2.25 | 2.03 to 2.50 | \<1e-04 | 3.8 |
| Sensitivity: Salmonella outbreaks only | 2,933 | 2.59 | 2.32 to 2.89 | \<1e-04 | 4.2 |
| Sensitivity: STEC outbreaks only | 651 | 2.27 | 1.83 to 2.83 | \<1e-04 | 3.7 |

``` r

fmt_or <- function(i) sprintf("%.2f (95%% CI %.2f to %.2f)", res$OR[i], res$lo[i], res$hi[i])
or_unadj <- fmt_or(2); or_adj <- fmt_or(4); or_ill <- fmt_or(5); or_nors <- fmt_or(6)
or_sal <- fmt_or(7); or_stec <- fmt_or(8)
disp_adj <- sprintf("%.1f", res$Dispersion[4])
```

``` r

res$Model <- factor(res$Model, levels = rev(res$Model))
ggplot(res, aes(OR, Model)) +
  geom_vline(xintercept = 1, linetype = 2, colour = "grey50") +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = .2, orientation = "y", colour = "#4477AA") +
  geom_point(colour = "#4477AA", size = 2) +
  scale_x_log10() +
  labs(x = "Odds ratio for hospitalization, multistate vs single-state (log scale)", y = NULL)
```

![](nors_multistate_files/figure-html/forest-1.png)

The full set of coefficients from the primary adjusted model:

``` r

s1 <- summary(m1)$coefficients
full <- data.frame(Term = rownames(s1), OR = exp(s1[, 1]),
                   lo = exp(s1[, 1] - 1.96 * s1[, 2]), hi = exp(s1[, 1] + 1.96 * s1[, 2]))
full <- full[full$Term != "(Intercept)", ]
full$Term <- sub("^etiology_group", "Etiology: ", full$Term)
full$Term <- sub("^period", "Period: ", full$Term)
full$Term <- sub("^ifsac_grp", "IFSAC: ", full$Term)
full$Term <- sub("^exposureMultistate", "Multistate (vs single-state)", full$Term)
knitr::kable(transmute(full, Term, `Odds ratio` = sprintf("%.2f", OR),
                       `95% CI` = sprintf("%.2f to %.2f", lo, hi)),
             row.names = FALSE,
             caption = "Reference levels: single-state, Norovirus, 1998-2008, IFSAC not classified.")
```

| Term                         | Odds ratio | 95% CI           |
|:-----------------------------|:-----------|:-----------------|
| Multistate (vs single-state) | 2.29       | 2.09 to 2.50     |
| Etiology: Salmonella         | 12.06      | 10.73 to 13.55   |
| Etiology: STEC               | 20.63      | 17.79 to 23.94   |
| Etiology: Listeria           | 469.22     | 298.69 to 737.14 |
| Etiology: Clostridium        | 1.16       | 0.91 to 1.49     |
| Etiology: Campylobacter      | 4.42       | 3.45 to 5.67     |
| Etiology: Other bacterial    | 3.73       | 3.16 to 4.39     |
| Etiology: Other viral        | 11.43      | 9.13 to 14.30    |
| Etiology: Chemical/toxin     | 7.22       | 5.46 to 9.55     |
| Etiology: Parasitic          | 2.02       | 1.51 to 2.70     |
| Etiology: Other              | 8.51       | 3.06 to 23.65    |
| Etiology: Multiple agents    | 2.92       | 2.23 to 3.83     |
| Etiology: Unknown            | 1.27       | 1.07 to 1.50     |
| Period: 2009-2015            | 1.08       | 1.00 to 1.17     |
| Period: 2016-2023            | 1.18       | 1.10 to 1.28     |
| IFSAC: Beef                  | 1.04       | 0.89 to 1.21     |
| IFSAC: Chicken               | 1.01       | 0.86 to 1.18     |
| IFSAC: Dairy                 | 1.19       | 0.96 to 1.47     |
| IFSAC: Eggs                  | 0.85       | 0.68 to 1.06     |
| IFSAC: Fish                  | 0.90       | 0.68 to 1.17     |
| IFSAC: Fruits                | 1.21       | 1.04 to 1.41     |
| IFSAC: Grains-beans          | 0.61       | 0.41 to 0.92     |
| IFSAC: Mollusks              | 1.09       | 0.82 to 1.45     |
| IFSAC: Multiple              | 0.84       | 0.77 to 0.92     |
| IFSAC: Other single category | 0.90       | 0.80 to 1.02     |
| IFSAC: Pork                  | 0.95       | 0.79 to 1.14     |
| IFSAC: Turkey                | 0.78       | 0.62 to 0.98     |
| IFSAC: Vegetable Row Crops   | 1.12       | 0.94 to 1.34     |

Reference levels: single-state, Norovirus, 1998-2008, IFSAC not
classified. {.table .caption-top}

## Findings

1.  **Unadjusted, multistate outbreaks have a much larger share of cases
    hospitalized.** The pooled proportions are 29.2% for multistate and
    4.5% for single-state outbreaks, an odds ratio of 8.74 (95% CI 8.15
    to 9.38).
2.  **Most of that difference is explained by which pathogens are
    involved.** After adjustment for etiology group, period and IFSAC
    category the odds ratio is 2.29 (95% CI 2.09 to 2.50), so the odds
    of hospitalization in multistate outbreaks are higher than in
    comparable single-state outbreaks. On the log-odds scale, adjustment
    removes 62% of the unadjusted association.
3.  **The direction of the result does not depend on the choice of
    denominator or period.** With illnesses as trials, as originally
    proposed, the adjusted odds ratio is somewhat smaller, 1.94 (95% CI
    1.78 to 2.12). Restricting to the NORS era (2009-2023) gives 2.25
    (95% CI 2.03 to 2.50).
4.  **Within single pathogens the picture is the same in direction.**
    Among *Salmonella* outbreaks the odds ratio is 2.59 (95% CI 2.32 to
    2.89), and among STEC outbreaks it is 2.27 (95% CI 1.83 to 2.83).
5.  **Overdispersion is large.** The dispersion estimate in the primary
    model is 4.3, so plain binomial confidence intervals would be much
    too narrow. All intervals quoted here use the quasi-binomial
    standard errors.
6.  **Descriptively**, multistate outbreaks are a small but growing
    share of foodborne outbreaks (1.3% in 1998-2008, 7.3% in 2016-2023)
    and are dominated by *Salmonella*, STEC and *Listeria* (88.8% of
    them).

In short, outbreaks that cross state lines do put a larger share of
their cases in hospital, and the main reason visible in these data is
that they are caused by more severe pathogens. What remains after
adjustment is an association whose size is shown in the table above. The
limitations below explain why it should not be read as an effect of the
supply chain itself.

## Limitations

- **Detection bias.** Multistate outbreaks are mostly found by matching
  laboratory isolates across states (PulseNet). A case enters such an
  outbreak only if a patient saw a clinician, gave a specimen and had it
  cultured and subtyped, which favours severe illness. Single-state
  outbreaks are often found through complaints about an event or
  restaurant and include many mild cases. Some of the remaining
  association is therefore likely produced by how cases are found. For
  the same reason, adjusting for etiology may over- or under-correct:
  the pathogens PulseNet tracks are exactly those for which multistate
  outbreaks are detectable.
- **Missing hospitalization information.** 19.3% of foodborne outbreaks
  could not enter the model, and the usable share differs by exposure
  and year. If outbreaks without this information differ in severity,
  the estimates are biased. The analysis is complete-case and does not
  model the missingness.
- **Etiology is missing or unconfirmed for many outbreaks.** Outbreaks
  with no etiology are kept as an “Unknown” level, and confirmed and
  suspected agents are treated alike. Grouping several hundred agent
  strings into broad classes leaves residual confounding within classes
  (for example, *Salmonella* serotypes differ in severity).
- **IFSAC category exists only for a subset.** It is assigned only when
  a single food is implicated. Most outbreaks fall in “Not classified”
  or “Multiple”, so this adjustment is weak.
- **Reporting changed over time.** Foodborne records run from 1998 to
  2023, across the 2009 change from eFORS to NORS, the spread of
  whole-genome sequencing in the late 2010s, and the fall in reporting
  during 2020. Period adjustment is coarse.
- **Exposure is binary.** NORS does not list the states involved, so a
  two-state outbreak and a forty-state outbreak are treated alike, and
  nothing here identifies imported food. Multistate status is only a
  proxy for supply-chain reach.
- **No patient-level data.** Age and underlying illness, which drive
  hospitalization, are not available, and outbreaks are weighted by
  their number of cases with known status.
- **These are associations, not causal effects.**

## Session information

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
    [1] tidyr_1.3.2        dplyr_1.2.1        ggplot2_4.0.4      finalproject_1.0.0

    loaded via a namespace (and not attached):
     [1] gtable_0.3.6        jsonlite_2.0.0      compiler_4.6.2
     [4] tidyselect_1.2.1    jquerylib_0.1.4     scales_1.4.0
     [7] yaml_2.3.12         fastmap_1.2.0       R6_2.6.1
    [10] labeling_0.4.3      generics_0.1.4      knitr_1.52
    [13] htmlwidgets_1.6.4   tibble_3.3.1        bslib_0.12.0
    [16] pillar_1.11.1       RColorBrewer_1.1-3  rlang_1.3.0
    [19] DT_0.34.0           cachem_1.1.0        xfun_0.62
    [22] sass_0.5.0          S7_1.0.0            otel_0.3.0
    [25] viridisLite_0.4.3   plotly_4.12.1       cli_3.6.6
    [28] withr_3.0.3         magrittr_2.0.5      crosstalk_1.2.2
    [31] digest_0.6.39       grid_4.6.2          lifecycle_1.0.5
    [34] vctrs_0.7.3         data.table_1.18.6.1 evaluate_1.0.5
    [37] glue_1.8.1          farver_2.1.2        httr_1.4.9
    [40] rmarkdown_2.32      purrr_1.2.2         tools_4.6.2
    [43] pkgconfig_2.0.3     htmltools_0.5.9    
