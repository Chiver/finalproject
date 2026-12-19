# Parse the number of recalled units

Reads the first number in the "units" statement of a recall, for example
`"About 472,850 (In addition, about 23,280 were sold in Canada)"` gives
472850 and `"About 1.2 million"` gives 1200000.

## Usage

``` r
parse_units(text)
```

## Arguments

- text:

  character vector of unit statements.

## Value

numeric vector; `NA` when no number can be read.

## Examples

``` r
parse_units(c("About 472,850 (In addition, about 23,280 were sold in Canada)",
              "About 1.2 million", "Unknown"))
#> [1]  472850 1200000      NA
```
