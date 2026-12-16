# Draw Mitundu and Malingunde EPA boundaries from the supplied shapefile.
required_packages <- c("sf", "ggplot2", "patchwork")
missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages)) install.packages(missing_packages)

library(sf)
library(ggplot2)
library(patchwork)

# The other shapefile parts (.dbf, .shx, etc.) should stay beside this .shp.
shp_path <- file.path("data", "newepas", "newepas.shp")
out_dir <- "outputs"
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

if (!file.exists(shp_path)) {
  stop("Could not find the shapefile: ", shp_path)
}

epa <- st_read(shp_path, quiet = TRUE)
if (!all(c("NAME", "HECTARES") %in% names(epa))) {
  stop("Expected NAME and HECTARES columns in the shapefile.")
}

# The .prj file was missing, but the supplied CRS is EPSG:32736
# (WGS 84 / UTM zone 36S). Assigning it labels the existing coordinates;
# it does not transform them.
if (is.na(st_crs(epa))) {
  st_crs(epa) <- 32736
} else if (st_crs(epa) != st_crs(32736)) {
  stop("The shapefile CRS does not match the supplied EPSG:32736.")
}

target_names <- c("Malingunde", "Mitundu")
target <- epa[epa$NAME %in% target_names, ]
if (nrow(target) != 2) {
  stop("Could not find both Malingunde and Mitundu in the NAME field.")
}
context <- epa[!epa$NAME %in% target_names, ]

mal <- target[target$NAME == "Malingunde", ]
mit <- target[target$NAME == "Mitundu", ]
mal_label <- st_point_on_surface(mal)
mit_label <- st_point_on_surface(mit)

# Map colors
paper <- "#fffefa"
ink <- "#26332f"
muted <- "#65716b"
line <- "#cbd2cc"
context_fill <- "#e5eae5"
context_line <- "#98a49d"
mal_fill <- "#e8a343"
mal_line <- "#9e651c"
mit_fill <- "#4f9f92"
mit_line <- "#236c62"
accent <- "#b15b35"

# Main detail map. Limits are in the shapefile's coordinate units.
main_map <- ggplot() +
  geom_sf(data = context, fill = context_fill, color = context_line,
          linewidth = 0.18) +
  geom_sf(data = mal, fill = mal_fill, color = mal_line, linewidth = 0.35) +
  geom_sf(data = mit, fill = mit_fill, color = mit_line, linewidth = 0.35) +
  geom_sf_label(data = mal_label, aes(label = NAME),
                nudge_x = -9000, nudge_y = 5000,
                fill = paper, color = ink, fontface = "bold", size = 3.2,
                label.padding = grid::unit(0.15, "lines"), linewidth = 0.25) +
  geom_sf_label(data = mit_label, aes(label = NAME),
                nudge_x = 9000, nudge_y = -4000,
                fill = paper, color = ink, fontface = "bold", size = 3.2,
                label.padding = grid::unit(0.15, "lines"), linewidth = 0.25) +
  # North arrow: higher source Y coordinates are north on this projected grid.
  annotate("text", x = 650000, y = 8477000, label = "N",
           color = ink, fontface = "bold", size = 4) +
  annotate("segment", x = 650000, xend = 650000,
           y = 8469000, yend = 8475000, color = ink, linewidth = 0.5,
           arrow = grid::arrow(length = grid::unit(0.12, "inches"),
                               type = "closed")) +
  # A more visible 20 km bar, split into two 10 km blocks.
  annotate("rect", xmin = 524000, xmax = 534000,
           ymin = 8380000, ymax = 8382400, fill = ink, color = ink) +
  annotate("rect", xmin = 534000, xmax = 544000,
           ymin = 8380000, ymax = 8382400, fill = paper, color = ink) +
  annotate("text", x = 545000, y = 8377900, label = "20 km",
           hjust = 0, color = ink, fontface = "bold", size = 3.4) +
  coord_sf(xlim = c(520000, 660000), ylim = c(8375000, 8480000),
           expand = FALSE, datum = NA) +
  labs(title = "LOCAL DETAIL") +
  theme_void(base_size = 11) +
  theme(
    plot.title = element_text(size = 10, face = "bold", color = muted,
                              margin = margin(b = 5)),
    panel.background = element_rect(fill = paper, color = line, linewidth = 0.4),
    plot.background = element_rect(fill = paper, color = line, linewidth = 0.4),
    plot.margin = margin(5, 5, 5, 5)
  )

# Locator showing every polygon in the supplied layer, with the detail extent marked.
locator_map <- ggplot() +
  geom_sf(data = context, fill = context_fill, color = context_line,
          linewidth = 0.12) +
  geom_sf(data = mal, fill = mal_fill, color = mal_line, linewidth = 0.2) +
  geom_sf(data = mit, fill = mit_fill, color = mit_line, linewidth = 0.2) +
  annotate("rect", xmin = 520000, xmax = 660000,
           ymin = 8375000, ymax = 8480000, fill = NA,
           color = accent, linetype = "dashed", linewidth = 0.45) +
  coord_sf(xlim = c(464000, 814500), ylim = c(8100000, 8970000),
           expand = FALSE, datum = NA) +
  labs(title = "MALAWI LOCATOR",
       subtitle = "All EPA polygons in supplied layer") +
  theme_void(base_size = 10) +
  theme(
    plot.title = element_text(size = 10, face = "bold", color = muted,
                              margin = margin(b = 3)),
    plot.subtitle = element_text(size = 9, color = muted,
                                 margin = margin(b = 4)),
    panel.background = element_rect(fill = paper, color = line, linewidth = 0.4),
    plot.background = element_rect(fill = paper, color = line, linewidth = 0.4),
    plot.margin = margin(5, 5, 5, 5)
  )

# Compact legend. The map labels and swatches carry the EPA names and colors.
legend_map <- ggplot() +
  annotate("text", x = 0.04, y = 0.95, label = "SELECTED EPAs",
           hjust = 0, fontface = "bold", color = muted, size = 3.3) +
  annotate("rect", xmin = 0.04, xmax = 0.10, ymin = 0.79, ymax = 0.85,
           fill = mal_fill, color = mal_line) +
  annotate("text", x = 0.14, y = 0.82, label = "Malingunde",
           hjust = 0, fontface = "bold", color = ink, size = 3.6) +
  annotate("rect", xmin = 0.04, xmax = 0.10, ymin = 0.69, ymax = 0.75,
           fill = mit_fill, color = mit_line) +
  annotate("text", x = 0.14, y = 0.72, label = "Mitundu",
           hjust = 0, fontface = "bold", color = ink, size = 3.6) +
  annotate("rect", xmin = 0.04, xmax = 0.10, ymin = 0.59, ymax = 0.65,
           fill = context_fill, color = context_line) +
  annotate("text", x = 0.14, y = 0.62, label = "Other EPA boundaries",
           hjust = 0, color = muted, size = 3.3) +
  coord_cartesian(xlim = c(0, 1), ylim = c(0.4, 1), clip = "off") +
  theme_void() +
  theme(plot.background = element_rect(fill = paper, color = NA),
        plot.margin = margin(2, 5, 5, 5))

# Put the local detail map beside the locator and legend.
right_column <- locator_map / legend_map +
  plot_layout(heights = c(1.25, 0.7))
map <- main_map | right_column
map <- map +
  plot_layout(widths = c(1.75, 1)) +
  plot_annotation(
    title = "Mitundu & Malingunde",
    subtitle = "EPA boundaries in central Malawi",
    caption = paste0(
      "Source: supplied newepas shapefile (193 records). CRS: EPSG:32736 ",
      "(WGS 84 / UTM zone 36S).\nScale bar shown in metres."
    ),
    theme = theme(
      plot.background = element_rect(fill = "#fbfaf6", color = NA),
      plot.title = element_text(size = 25, face = "bold", color = ink,
                                margin = margin(t = 8, b = 2)),
      plot.subtitle = element_text(size = 12, color = muted,
                                   margin = margin(b = 12)),
      plot.caption = element_text(size = 8.5, color = muted,
                                  hjust = 0, lineheight = 1.1,
                                  margin = margin(t = 10)),
      plot.margin = margin(10, 12, 8, 12)
    )
  )

# Export at A4 landscape proportions. The RStudio plot pane may be too narrow
# for this side-by-side layout; open the saved landscape files for full view.
ggsave(file.path(out_dir, "mitundu-malingunde-epa-map.png"), map,
       width = 11.69, height = 8.27, units = "in", dpi = 300,
       bg = "#fbfaf6")
ggsave(file.path(out_dir, "mitundu-malingunde-epa-map.svg"), map,
       width = 11.69, height = 8.27, units = "in", device = grDevices::svg,
       bg = "#fbfaf6")
ggsave(file.path(out_dir, "mitundu-malingunde-epa-map.pdf"), map,
       width = 11.69, height = 8.27, units = "in", device = grDevices::pdf,
       bg = "#fbfaf6")
message("Saved PNG, SVG, and PDF maps in: ", out_dir)



