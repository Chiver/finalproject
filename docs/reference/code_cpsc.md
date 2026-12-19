# Add the analysis variables to the flattened CPSC recalls

Runs
[`classify_channel()`](https://chiver.github.io/finalproject/reference/classify_channel.md),
[`classify_origin()`](https://chiver.github.io/finalproject/reference/classify_origin.md),
[`parse_injuries()`](https://chiver.github.io/finalproject/reference/parse_injuries.md),
[`parse_units()`](https://chiver.github.io/finalproject/reference/parse_units.md),
[`classify_product()`](https://chiver.github.io/finalproject/reference/classify_product.md)
and
[`classify_hazard()`](https://chiver.github.io/finalproject/reference/classify_hazard.md)
on the raw text columns of
[cpscrecalls](https://chiver.github.io/finalproject/reference/cpscrecalls.md)
and builds the exposure used in the cross-border e-commerce vignette.

## Usage

``` r
code_cpsc(x)
```

## Arguments

- x:

  a data.frame like
  [cpscrecalls](https://chiver.github.io/finalproject/reference/cpscrecalls.md).

## Value

`x` with added columns `year`, `channel`, `origin`, `exposure`,
`any_injury`, `any_death`, `n_incidents`, `units`, `category`,
`for_children` and `hazard`.

## Examples

``` r
data("cpscrecalls", package = "finalproject")
rec <- code_cpsc(cpscrecalls)
table(rec$exposure)
#> 
#>             Offline only              Omnichannel     Domestic online-only 
#>                     1012                     1454                       85 
#> Cross-border online-only                  Unknown 
#>                      674                        6 
```
