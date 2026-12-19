# Tidy the CDC NORS outbreak records into one data frame

The `waterborne` dataset is a list with one element per outbreak, as
returned by the CDC Socrata API. Each element is a named list of
character values, and fields that are empty for an outbreak are simply
absent. This function turns that list into a rectangular data frame with
one row per outbreak, converts the count fields to numbers, and adds a
few derived variables used in the `nors_multistate` vignette.

## Usage

``` r
tidy_waterborne(x)
```

## Arguments

- x:

  A list of outbreak records with the structure of `waterborne`.

## Value

A data frame with one row per outbreak and these columns:

- year, month:

  Numeric year and month of first illness onset.

- state:

  Reporting state, territory, or `"Multistate"`.

- primary_mode:

  Primary mode of transmission (Food, Water, ...).

- etiology, etiology_status, serotype_or_genotype:

  Agent fields; several agents are separated by semicolons.

- setting:

  Setting of exposure or food preparation.

- illnesses, hospitalizations, deaths:

  Numeric counts.

- info_on_hospitalizations, info_on_deaths:

  Number of ill persons for whom hospitalization or survival status was
  known.

- food_vehicle, food_contaminated_ingredient, ifsac_category:

  Food fields, mostly present for foodborne outbreaks only.

- water_exposure, water_type, animal_type:

  Fields for waterborne and animal-contact outbreaks.

- date:

  `Date`, the first day of the outbreak month.

- multistate:

  `TRUE` when `state` is `"Multistate"`, that is, exposure occurred in
  more than one state.

- region:

  Census region from
  [datasets::state.region](https://rdrr.io/r/datasets/state.html), with
  the District of Columbia assigned to the South. `NA` for multistate
  outbreaks and territories.

- etiology_group:

  Coarse grouping of `etiology` (factor).

## Examples

``` r
data("waterborne", package = "finalproject")
nors <- tidy_waterborne(waterborne[1:200])
table(nors$primary_mode, nors$multistate)
#>        
#>         FALSE
#>   Water   200
```
