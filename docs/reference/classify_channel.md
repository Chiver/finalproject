# Classify the sales channel of a recall from its "Sold At" text

Applies a fixed dictionary of regular expressions to the free-text "Sold
At" statement of a CPSC recall notice (for example, "Sold exclusively
online at Amazon.com from March 2021 through May 2023"). A statement is
flagged as *online* when it mentions online sale, a web address or a
marketplace, and as *physical* when it mentions stores, dealers,
showrooms or similar outlets. Phrases such as "online stores" are
removed before the physical check.

## Usage

``` r
classify_channel(sold_at)
```

## Arguments

- sold_at:

  character vector of "Sold At" statements.

## Value

a factor with levels `"Offline only"`, `"Omnichannel"`, `"Online only"`
and `"Unknown"` (missing or empty text).

## Examples

``` r
classify_channel(c(
  "Exclusively online at Amazon.com from March 2021 through May 2023 for about $30.",
  "Home Depot stores nationwide and online at Amazon.com for about $30.",
  "Authorized Kubota dealers nationwide from June 2015 through June 2017.",
  NA))
#> [1] Online only  Omnichannel  Offline only Unknown     
#> Levels: Offline only Omnichannel Online only Unknown
```
