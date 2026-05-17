# ============================================================
#  05_normalisasi_bps.R
#  Gabung data populasi BPS, hitung rasio per 10.000 pddk
#  Input : per_provinsi + data/raw/Penduduk_BPS_Provinsi_2026.xlsx
#  Output: data_bersih (per provinsi + rasio), gini_rasio
# ============================================================

library(readxl); library(dplyr); library(stringr); library(ineq)

# Load BPS
bps_raw <- read_excel("data/raw/Penduduk_BPS_Provinsi_2026.xlsx")

bps_prov <- bps_raw %>%
  select(provinsi_bps = 1, populasi_ribu = 2) %>%
  filter(!is.na(provinsi_bps), !is.na(populasi_ribu)) %>%
  filter(!str_detect(as.character(provinsi_bps),
                     "(?i)indonesia|catatan|proyeksi")) %>%
  mutate(
    populasi     = as.numeric(populasi_ribu) * 1000,
    provinsi_key = str_squish(str_to_upper(as.character(provinsi_bps))),
    provinsi_key = case_when(
      provinsi_key == "DI YOGYAKARTA" ~ "DAERAH ISTIMEWA YOGYAKARTA",
      TRUE ~ provinsi_key
    )
  ) %>%
  filter(!is.na(populasi))

# Gabung dengan SPPG
sppg_prov <- df %>%
  count(provinsi, name = "jumlah_sppg") %>%
  mutate(provinsi_key = provinsi)

data_prov <- sppg_prov %>%
  left_join(bps_prov %>% select(provinsi_key, provinsi_bps, populasi),
            by = "provinsi_key") %>%
  mutate(
    rasio_per_10rb  = round(jumlah_sppg / populasi * 10000, 4),
    persen_nasional = round(jumlah_sppg / sum(jumlah_sppg) * 100, 2)
  )

# Cek tidak cocok
n_miss <- sum(is.na(data_prov$populasi))
if (n_miss > 0) {
  cat("Provinsi tidak cocok:", n_miss, "\n")
  print(data_prov %>% filter(is.na(populasi)) %>% select(provinsi))
}

data_bersih <- data_prov %>% filter(!is.na(populasi))

# Gini rasio
gini_absolut <- Gini(data_bersih$jumlah_sppg)
gini_rasio   <- Gini(data_bersih$rasio_per_10rb)

cat("\n==================================================\n")
cat("Gini jumlah absolut  (antar provinsi):", round(gini_absolut, 4), "\n")
cat("Gini rasio/10rb pddk (antar provinsi):", round(gini_rasio,   4), "\n")
cat("==================================================\n")

# Lorenz perbandingan
lc_abs  <- Lc(data_bersih$jumlah_sppg)
lc_norm <- Lc(data_bersih$rasio_per_10rb)
lc_df2 <- bind_rows(
  data.frame(p = lc_abs$p,  L = lc_abs$L,  tipe = "Jumlah absolut"),
  data.frame(p = lc_norm$p, L = lc_norm$L, tipe = "Rasio per 10.000 pddk")
)

g_lorenz2 <- ggplot(lc_df2, aes(x = p, y = L, color = tipe)) +
  geom_line(linewidth = 1.2) +
  geom_abline(slope = 1, intercept = 0, linetype = "dotted", color = "gray60") +
  annotate("text", x = 0.45, y = 0.20,
           label = paste0("Gini absolut = ", round(gini_absolut, 3)),
           size = 4, color = "#185FA5", fontface = "bold") +
  annotate("text", x = 0.45, y = 0.11,
           label = paste0("Gini normalisasi = ", round(gini_rasio, 3)),
           size = 4, color = "#C00000", fontface = "bold") +
  scale_color_manual(values = c("#185FA5", "#C00000")) +
  scale_x_continuous(labels = percent_format()) +
  scale_y_continuous(labels = percent_format()) +
  labs(
    title   = "Lorenz Curve: Jumlah Absolut vs Normalisasi Populasi",
    subtitle = "Antar 38 provinsi se-Indonesia",
    x = "Kumulatif % provinsi", y = "Kumulatif % SPPG",
    color = NULL,
    caption = "Sumber: Data SPPG Nasional & BPS 2026"
  ) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        panel.grid.minor = element_blank())

ggsave("output/figures/05_lorenz_perbandingan.png", g_lorenz2,
       width = 9, height = 7, dpi = 300, bg = "white")

# Ekspor tabel
write.csv(data_bersih, "output/tables/tabel_rasio_per_provinsi.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
cat("Tabel rasio tersimpan di output/tables/\n")
