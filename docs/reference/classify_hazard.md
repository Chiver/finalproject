# Assign a primary hazard type from the hazard statement

Assign a primary hazard type from the hazard statement

## Usage

``` r
classify_hazard(text)
```

## Arguments

- text:

  character vector of hazard statements.

## Value

a factor of hazard types. When several hazards are named, the first
match in the order of the factor levels is used.

## Examples

``` r
classify_hazard(c("The battery can overheat, posing fire and burn hazards.",
                  "Small parts can detach, posing a choking hazard."))
#> [1] Fire/burn         Choking/ingestion
#> 8 Levels: Fire/burn Choking/ingestion ... Other
```
