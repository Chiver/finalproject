# Parse the "Injuries" statement of a recall notice

Turns the free-text incident and injury statement of a CPSC recall into
analysis variables. Negated phrases ("No injuries have been reported",
"no injuries or deaths", "None reported") are removed first. The
remaining text is then searched for words that describe bodily harm.

## Usage

``` r
parse_injuries(text)
```

## Arguments

- text:

  character vector of injury statements.

## Value

a data.frame with one row per element of `text` and the columns
`any_injury` (logical: at least one injury, illness or death reported),
`any_death` (logical) and `n_incidents` (the first count of reports,
incidents or complaints named in the text; 0 when none are reported and
`NA` when no count can be read).

## Examples

``` r
parse_injuries(c(
  "None reported",
  "The firm has received seven reports of overheating. No injuries have been reported.",
  "CPSC has received 31 reports of flame jetting, resulting in 19 burn injuries."))
#>   any_injury any_death n_incidents
#> 1      FALSE     FALSE           0
#> 2      FALSE     FALSE           7
#> 3       TRUE     FALSE          31
```
