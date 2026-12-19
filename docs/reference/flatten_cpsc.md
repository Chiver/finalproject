# Flatten the nested CPSC recall JSON

Each recall in the API response holds several lists (products, injuries,
retailers, manufacturer countries and so on). This function pastes the
elements of each list together with `"; "` so that a recall is one row.
No text is recoded here.

## Usage

``` r
flatten_cpsc(x)
```

## Arguments

- x:

  the list returned by `jsonlite::fromJSON(..., simplifyVector = FALSE)`
  for a CPSC recall query.

## Value

a data.frame with one row per recall.
