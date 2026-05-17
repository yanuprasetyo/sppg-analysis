# ============================================================
#  08_peta_choropleth.R
#  Peta choropleth Indonesia (sf + tmap + GADM)
#  Input : data_bersih (dari 05_normalisasi_bps.R)
# ============================================================

library(sf); library(tmap); library(geodata)
library(dplyr); library(stringr)

# ── Download shapefile GADM ───────────────────────────────
indonesia_sf <- gadm(country = "IDN", level = 1,
                     path = tempdir(), version = "4.1") %>%
  st_as_sf()

# ── Mapping nama GADM → nama SPPG ────────────────────────
peta_nama <- tribble(
  ~nama_gadm,              ~nama_sppg,
  "Aceh",                  "ACEH",
  "Bali",                  "BALI",
  "Bangka-Belitung",       "KEPULAUAN BANGKA BELITUNG",
  "Banten",                "BANTEN",
  "Bengkulu",              "BENGKULU",
  "Gorontalo",             "GORONTALO",
  "Jakarta Raya",          "DKI JAKARTA",
  "Jambi",                 "JAMBI",
  "Jawa Barat",            "JAWA BARAT",
  "Jawa Tengah",           "JAWA TENGAH",
  "Jawa Timur",            "JAWA TIMUR",
  "Kalimantan Barat",      "KALIMANTAN BARAT",
  "Kalimantan Selatan",    "KALIMANTAN SELATAN",
  "Kalimantan Tengah",     "KALIMANTAN TENGAH",
  "Kalimantan Timur",      "KALIMANTAN TIMUR",
  "Kalimantan Utara",      "KALIMANTAN UTARA",
  "Kepulauan Riau",        "KEPULAUAN RIAU",
  "Lampung",               "LAMPUNG",
  "Maluku",                "MALUKU",
  "Maluku Utara",          "MALUKU UTARA",
  "Nusa Tenggara Barat",   "NUSA TENGGARA BARAT",
  "Nusa Tenggara Timur",   "NUSA TENGGARA TIMUR",
  "Papua",                 "PAPUA",
  "Papua Barat",           "PAPUA BARAT",
  "Papua Barat Daya",      "PAPUA BARAT DAYA",
  "Papua Pegunungan",      "PAPUA PEGUNUNGAN",
  "Papua Selatan",         "PAPUA SELATAN",
  "Papua Tengah",          "PAPUA TENGAH",
  "Riau",                  "RIAU",
  "Sulawesi Barat",        "SULAWESI BARAT",
  "Sulawesi Selatan",      "SULAWESI SELATAN",
  "Sulawesi Tengah",       "SULAWESI TENGAH",
  "Sulawesi Tenggara",     "SULAWESI TENGGARA",
  "Sulawesi Utara",        "SULAWESI UTARA",
  "Sumatera Barat",        "SUMATERA BARAT",
  "Sumatera Selatan",      "SUMATERA SELATAN",
  "Sumatera Utara",        "SUMATERA UTARA",
  "Yogyakarta",            "DAERAH ISTIMEWA YOGYAKARTA"
)

indonesia_sf <- indonesia_sf %>%
  left_join(peta_nama, by = c("NAME_1" = "nama_gadm")) %>%
  left_join(data_bersih %>%
    select(provinsi, jumlah_sppg, populasi, rasio_per_10rb),
    by = c("nama_sppg" = "provinsi")) %>%
  mutate(kategori = factor(case_when(
    rasio_per_10rb >= 1.0               ~ "Tinggi (≥ 1,0)",
    rasio_per_10rb >= 0.7               ~ "Sedang-Tinggi (0,7–0,99)",
    rasio_per_10rb >= 0.5               ~ "Sedang-Rendah (0,5–0,69)",
    rasio_per_10rb <  0.5               ~ "Rendah (< 0,5)",
    TRUE                                ~ "Data tidak tersedia"
  ), levels = c("Tinggi (≥ 1,0)","Sedang-Tinggi (0,7–0,99)",
                "Sedang-Rendah (0,5–0,69)","Rendah (< 0,5)",
                "Data tidak tersedia")))

tmap_mode("plot")

# Peta 1: gradien kontinyu
peta1 <- tm_shape(indonesia_sf) +
  tm_polygons(col = "rasio_per_10rb", title = "SPPG per\n10.000 pddk",
    palette = "YlOrRd", style = "jenks", n = 5,
    border.col = "white", border.alpha = 0.5, lwd = 0.5) +
  tm_text(text = "NAME_1", size = 0.35, col = "gray20",
          remove.overlap = TRUE) +
  tm_layout(title = "Rasio Dapur SPPG per 10.000 Penduduk per Provinsi",
    title.size = 0.9, title.fontface = "bold",
    title.position = c("center","top"),
    legend.outside = TRUE, legend.outside.position = "right",
    frame = FALSE, bg.color = "white",
    inner.margins = c(0.05, 0.02, 0.08, 0.02)) +
  tm_credits("Sumber: Data SPPG Nasional & BPS 2026",
             position = c("left","bottom"), size = 0.55) +
  tm_compass(position = c("right","bottom"), size = 1.2) +
  tm_scale_bar(position = c("left","bottom"), text.size = 0.5)

tmap_save(peta1, "output/figures/08a_peta_choropleth_gradien.png",
          width = 14, height = 7, dpi = 300)

# Peta 2: kategori diskrit
peta2 <- tm_shape(indonesia_sf) +
  tm_polygons(col = "kategori", title = "Kategori Rasio\nSPPG/10.000 pddk",
    palette = c("#1a9641","#a6d96a","#fdae61","#d7191c","gray85"),
    border.col = "white", border.alpha = 0.6, lwd = 0.5) +
  tm_text(text = "NAME_1", size = 0.32, col = "gray15",
          remove.overlap = TRUE) +
  tm_layout(title = "Kategori Rasio Dapur SPPG per 10.000 Penduduk",
    title.size = 0.9, title.fontface = "bold",
    title.position = c("center","top"),
    legend.outside = TRUE, legend.outside.position = "right",
    frame = FALSE, bg.color = "white",
    inner.margins = c(0.05, 0.02, 0.08, 0.02)) +
  tm_credits("Sumber: Data SPPG Nasional & BPS 2026",
             position = c("left","bottom"), size = 0.55) +
  tm_compass(position = c("right","bottom"), size = 1.2) +
  tm_scale_bar(position = c("left","bottom"), text.size = 0.5)

tmap_save(peta2, "output/figures/08b_peta_choropleth_kategori.png",
          width = 14, height = 7, dpi = 300)

cat("Kedua peta tersimpan di output/figures/\n")
