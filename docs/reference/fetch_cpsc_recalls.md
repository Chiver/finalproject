# Download CPSC recall records and flatten them to a data frame

Queries the U.S. Consumer Product Safety Commission (CPSC) Recall
Retrieval Web Service at SaferProducts.gov. The service is public and
needs no key. The nested JSON is flattened to one row per recall with
[`flatten_cpsc()`](https://chiver.github.io/finalproject/reference/flatten_cpsc.md).

## Usage

``` r
fetch_cpsc_recalls(start = "2015-01-01", end = "2025-12-31", file = NULL)
```

## Arguments

- start, end:

  first and last recall date to retrieve, as `"YYYY-MM-DD"`.

- file:

  optional path to a JSON file that was saved from the API. When it is
  given, no request is made and the file is read instead.

## Value

a data.frame with one row per recall; see
[cpscrecalls](https://chiver.github.io/finalproject/reference/cpscrecalls.md)
for the columns.

## Examples

``` r
if (FALSE) { # \dontrun{
rec <- fetch_cpsc_recalls("2025-01-01", "2025-03-31")
dim(rec)
} # }
```
