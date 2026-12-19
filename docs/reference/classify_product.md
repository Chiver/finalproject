# Assign a product category from the recall title

The CPSC product type field is empty for most recalls, so the category
is derived from keywords in the recall title and product name. The first
matching category in this order is used: micromobility and batteries,
children's products and toys, furniture, household appliances and
electrical, clothing and textiles, vehicles and outdoor power equipment,
other.

## Usage

``` r
classify_product(text)
```

## Arguments

- text:

  character vector, usually `paste(title, product_name)`.

## Value

a factor of product categories.

## Examples

``` r
classify_product(c("E-Bike Batteries Recalled Due to Fire Hazard",
                   "Children's Pajamas Recalled", "18-Drawer Dressers Recalled"))
#> [1] Micromobility & batteries  Children's products & toys
#> [3] Furniture                 
#> 7 Levels: Micromobility & batteries Children's products & toys ... Other
```
