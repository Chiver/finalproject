# Package index

## CPSC recalls

Data and functions for the cross-border e-commerce analysis.

- [`cpscrecalls`](https://chiver.github.io/finalproject/reference/cpscrecalls.md)
  : CPSC consumer product recalls, 2015-2025
- [`fetch_cpsc_recalls()`](https://chiver.github.io/finalproject/reference/fetch_cpsc_recalls.md)
  : Download CPSC recall records and flatten them to a data frame
- [`flatten_cpsc()`](https://chiver.github.io/finalproject/reference/flatten_cpsc.md)
  : Flatten the nested CPSC recall JSON
- [`code_cpsc()`](https://chiver.github.io/finalproject/reference/code_cpsc.md)
  : Add the analysis variables to the flattened CPSC recalls
- [`classify_channel()`](https://chiver.github.io/finalproject/reference/classify_channel.md)
  : Classify the sales channel of a recall from its "Sold At" text
- [`classify_origin()`](https://chiver.github.io/finalproject/reference/classify_origin.md)
  : Classify where a recalled product was made
- [`parse_injuries()`](https://chiver.github.io/finalproject/reference/parse_injuries.md)
  : Parse the "Injuries" statement of a recall notice
- [`parse_units()`](https://chiver.github.io/finalproject/reference/parse_units.md)
  : Parse the number of recalled units
- [`classify_product()`](https://chiver.github.io/finalproject/reference/classify_product.md)
  : Assign a product category from the recall title
- [`classify_hazard()`](https://chiver.github.io/finalproject/reference/classify_hazard.md)
  : Assign a primary hazard type from the hazard statement

## CDC NORS outbreaks

Data and functions for the multistate outbreak analysis.

- [`waterborne`](https://chiver.github.io/finalproject/reference/waterborne.md)
  : data from CDC on waterborne and foodborne illness events
- [`tidy_waterborne()`](https://chiver.github.io/finalproject/reference/tidy_waterborne.md)
  : Tidy the CDC NORS outbreak records into one data frame
- [`etiology_group()`](https://chiver.github.io/finalproject/reference/etiology_group.md)
  : Group NORS etiology strings into a few broad classes

## Other class datasets

Datasets shipped with the course template. They are not used in the
reports.

- [`cdcmurd`](https://chiver.github.io/finalproject/reference/cdcmurd.md)
  : data from CDC on homicide rates by state by year
- [`cdcfiremort`](https://chiver.github.io/finalproject/reference/cdcfiremort.md)
  : data from CDC on rates of mortality by firearm by state by year
- [`gunleg`](https://chiver.github.io/finalproject/reference/gunleg.md)
  : data from RAND corporation on historical record of state
  legislatures actions on firearms control
