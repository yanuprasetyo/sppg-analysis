# ============================================================
#  03_deskriptif.R
#  Statistik deskriptif dan agregasi per wilayah
#  Input : df (dari 02_cleaning.R)
#  Output: per_provinsi, per_kabkota, per_kecamatan
# ============================================================

library(dplyr)

per_provinsi <- df %>%
  count(provinsi, name = "jumlah_sppg") %>%
  mutate(
    persen       = round(jumlah_sppg / sum(jumlah_sppg) * 100, 2),
    persen_label = paste0(persen, "%")
  ) %>%
  arrange(desc(jumlah_sppg))

per_kabkota <- df %>%
  count(provinsi, kabkota, name = "jumlah_sppg") %>%
  arrange(desc(jumlah_sppg))

per_kecamatan <- df %>%
  count(provinsi, kabkota, kecamatan, name = "jumlah_sppg") %>%
  arrange(desc(jumlah_sppg))

# Statistik ringkasan
stats <- per_kabkota %>%
  summarise(
    n_kabkota  = n(),
    total      = sum(jumlah_sppg),
    rata_rata  = round(mean(jumlah_sppg), 1),
    median     = median(jumlah_sppg),
    std_dev    = round(sd(jumlah_sppg), 1),
    min        = min(jumlah_sppg),
    max        = max(jumlah_sppg)
  )

cat("=== Statistik distribusi SPPG per kab/kota ===\n")
print(stats)

# Ekspor tabel
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
write.csv(per_provinsi, "output/tables/tabel_per_provinsi.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
write.csv(per_kabkota,  "output/tables/tabel_per_kabkota.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
cat("Tabel deskriptif tersimpan di output/tables/\n")
