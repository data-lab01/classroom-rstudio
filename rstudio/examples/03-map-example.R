# =============================================================
#  03 - Maps with sf and tmap       (Classroom RStudio example)
# =============================================================
library(sf); library(tmap)

# An example shapefile that comes with the sf package
counties <- st_read(system.file("shape/nc.shp", package = "sf"), quiet = TRUE)

# Static map
tmap_mode("plot")
tm_shape(counties) + tm_polygons("BIR74", title = "Births 1974")

# Interactive map (opens in the Viewer panel) -- uncomment to try:
# tmap_mode("view"); tm_shape(counties) + tm_polygons("BIR74")
