# Group NORS etiology strings into a few broad classes

The NORS `etiology` field has several hundred distinct values, and
outbreaks with more than one agent list them separated by semicolons.
This helper assigns each outbreak to one broad group. Outbreaks whose
listed agents fall in different groups are labelled `"Multiple agents"`.

## Usage

``` r
etiology_group(etiology)
```

## Arguments

- etiology:

  Character vector of NORS etiology strings.

## Value

A factor with levels Norovirus, Salmonella, STEC, Listeria, Clostridium,
Campylobacter, Other bacterial, Other viral, Chemical/toxin, Parasitic,
Other, Multiple agents and Unknown.

## Examples

``` r
etiology_group(c("Salmonella enterica", "Norovirus Genogroup II", NA,
                 "Bacillus cereus;Clostridium perfringens"))
#> [1] Salmonella      Norovirus       Unknown         Multiple agents
#> 13 Levels: Norovirus Salmonella STEC Listeria Clostridium ... Unknown
```
