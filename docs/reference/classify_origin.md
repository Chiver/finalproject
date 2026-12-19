# Classify where a recalled product was made

Classify where a recalled product was made

## Usage

``` r
classify_origin(countries)
```

## Arguments

- countries:

  character vector with the manufacturing countries of each recall,
  separated by `"; "` (the `countries` column of
  [cpscrecalls](https://chiver.github.io/finalproject/reference/cpscrecalls.md)).

## Value

a factor with levels `"United States"` (made only in the U.S.),
`"Imported"` (at least one other country listed) and `"Unknown"`.

## Examples

``` r
classify_origin(c("China", "United States", "United States; Mexico", NA))
#> [1] Imported      United States Imported      Unknown      
#> Levels: United States Imported Unknown
```
