# Mitundu and Malingunde EPA map

An R workflow and map output for the Mitundu and Malingunde Extension Planning Areas in Malawi.

![Map preview](outputs/mitundu-malingunde-epa-map.png)

## Files

- `R/draw_map.R` reads the shapefile, draws the two selected EPAs with surrounding boundaries and a locator, then exports PNG, SVG, and PDF files.
- `outputs/` contains the current PNG and editable SVG map.
- `data/newepas/` is where the source shapefile files belong. The source data is not included in this repository.

## Run the map

From the repository root in R or RStudio:

```r
source("R/draw_map.R")
```

The script installs `sf`, `ggplot2`, and `patchwork` if they are missing. Place the matching shapefile components (`newepas.shp`, `.dbf`, `.shx`, and any other sidecar files) in `data/newepas/` first. The generated PNG, SVG, and PDF go into `outputs/`.

## Coordinate reference system

The source geometry uses EPSG:32736, WGS 84 / UTM zone 36S. If the shapefile has no `.prj` metadata, the script assigns EPSG:32736 without changing the coordinates. If a present CRS conflicts with EPSG:32736, the script stops instead of silently relabeling the geometry.

The boundary dataset was supplied as `newepas`; its external attribution and data licence were not included in the working files. Add those details before redistributing the source data.
