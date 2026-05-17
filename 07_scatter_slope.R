# ============================================================
#  07_scatter_slope.R
#  Scatter plot absolut vs rasio + slope chart perubahan ranking
#  Input : data_bersih (dari 05_normalisasi_bps.R)
# ============================================================

library(ggplot2); library(dplyr); library(stringr)
library(scales); library(ggrepel); library(tidyr)

# ── Nama pendek provinsi ──────────────────────────────────
buat_nama_pendek <- function(df) {
  df %>% mutate(nama_pendek = case_when(
    provinsi == "DAERAH ISTIMEWA YOGYAKARTA" ~ "DIY",
    provinsi == "DKI JAKARTA"                ~ "DKI Jakarta",
    provinsi == "KEPULAUAN BANGKA BELITUNG"  ~ "Kep. Babel",
    provinsi == "KEPULAUAN RIAU"             ~ "Kep. Riau",
    provinsi == "KALIMANTAN BARAT"           ~ "Kalbar",
    provinsi == "KALIMANTAN TIMUR"           ~ "Kaltim",
    provinsi == "KALIMANTAN TENGAH"          ~ "Kalteng",
    provinsi == "KALIMANTAN SELATAN"         ~ "Kalsel",
    provinsi == "KALIMANTAN UTARA"           ~ "Kaltara",
    provinsi == "SULAWESI SELATAN"           ~ "Sulsel",
    provinsi == "SULAWESI TENGAH"            ~ "Sulteng",
    provinsi == "SULAWESI UTARA"             ~ "Sulut",
    provinsi == "SULAWESI TENGGARA"          ~ "Sultra",
    provinsi == "SULAWESI BARAT"             ~ "Sulbar",
    provinsi == "SUMATERA UTARA"             ~ "Sumut",
    provinsi == "SUMATERA BARAT"             ~ "Sumbar",
    provinsi == "SUMATERA SELATAN"           ~ "Sumsel",
    provinsi == "NUSA TENGGARA BARAT"        ~ "NTB",
    provinsi == "NUSA TENGGARA TIMUR"        ~ "NTT",
    provinsi == "PAPUA BARAT DAYA"           ~ "Papua BD",
    provinsi == "PAPUA TENGAH"               ~ "Papua Tgh",
    provinsi == "PAPUA SELATAN"              ~ "Papua Sel",
    provinsi == "PAPUA PEGUNUNGAN"           ~ "Papua Peg",
    provinsi == "PAPUA BARAT"               ~ "Papua Barat",
    provinsi %in% c("PAPUA","P A P U A")     ~ "Papua",
    TRUE ~ str_to_title(provinsi)
  ))
}

# ── Scatter plot ──────────────────────────────────────────
data_scatter <- data_bersih %>%
  buat_nama_pendek() %>%
  mutate(kawasan = case_when(
    provinsi %in% c("JAWA BARAT","JAWA TENGAH","JAWA TIMUR",
                    "DAERAH ISTIMEWA YOGYAKARTA","BANTEN","DKI JAKARTA") ~ "Jawa",
    provinsi %in% c("SUMATERA UTARA","SUMATERA BARAT","SUMATERA SELATAN",
                    "LAMPUNG","RIAU","ACEH","JAMBI","BENGKULU",
                    "KEPULAUAN RIAU","KEPULAUAN BANGKA BELITUNG") ~ "Sumatera",
    provinsi %in% c("KALIMANTAN BARAT","KALIMANTAN TIMUR","KALIMANTAN TENGAH",
                    "KALIMANTAN SELATAN","KALIMANTAN UTARA") ~ "Kalimantan",
    provinsi %in% c("SULAWESI SELATAN","SULAWESI TENGAH","SULAWESI UTARA",
                    "SULAWESI TENGGARA","SULAWESI BARAT","GORONTALO") ~ "Sulawesi",
    provinsi %in% c("PAPUA","PAPUA BARAT","PAPUA BARAT DAYA","PAPUA TENGAH",
                    "PAPUA SELATAN","PAPUA PEGUNUNGAN","P A P U A") ~ "Papua",
    TRUE ~ "Bali & Nusa"
  ))

warna_kawasan <- c("Jawa"="#185FA5","Sumatera"="#0F6E56","Kalimantan"="#BA7517",
                   "Sulawesi"="#993C1D","Papua"="#A32D2D","Bali & Nusa"="#533AB7")
avg_abs   <- mean(data_scatter$jumlah_sppg)
avg_rasio <- mean(data_scatter$rasio_per_10rb)

g_scatter <- ggplot(data_scatter,
    aes(x = jumlah_sppg, y = rasio_per_10rb, color = kawasan)) +
  geom_vline(xintercept = avg_abs,   linetype = "dashed", color = "gray70", linewidth = 0.5) +
  geom_hline(yintercept = avg_rasio, linetype = "dashed", color = "gray70", linewidth = 0.5) +
  geom_point(aes(size = populasi / 1e6), alpha = 0.75) +
  geom_text_repel(aes(label = nama_pendek),
    size = 2.8, max.overlaps = 38,
    segment.size = 0.3, segment.color = "gray60",
    box.padding = 0.4, point.padding = 0.2) +
  scale_color_manual(values = warna_kawasan) +
  scale_size_continuous(range = c(2, 10), guide = "none") +
  scale_x_continuous(labels = comma_format(big.mark = ".")) +
  labs(title = "Jumlah SPPG Absolut vs Rasio per 10.000 Penduduk per Provinsi",
       subtitle = "Ukuran titik proporsional dengan jumlah penduduk | Garis = rata-rata nasional",
       x = "Jumlah SPPG (absolut)", y = "SPPG per 10.000 penduduk",
       color = "Kawasan", caption = "Sumber: Data SPPG Nasional & BPS 2026") +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom", panel.grid.minor = element_blank())

ggsave("output/figures/07a_scatter_absolut_vs_rasio.png", g_scatter,
       width = 11, height = 8, dpi = 300, bg = "white")

# ── Slope chart peringkat ─────────────────────────────────
slope_data <- data_bersih %>%
  buat_nama_pendek() %>%
  mutate(
    rank_absolut = rank(-jumlah_sppg,   ties.method = "first"),
    rank_rasio   = rank(-rasio_per_10rb, ties.method = "first"),
    perubahan    = rank_absolut - rank_rasio,
    arah = case_when(
      perubahan >  3 ~ "naik",
      perubahan < -3 ~ "turun",
      TRUE           ~ "stabil"
    )
  )

slope_long <- slope_data %>%
  select(nama_pendek, rank_absolut, rank_rasio, arah, perubahan) %>%
  pivot_longer(cols = c(rank_absolut, rank_rasio),
               names_to = "metrik", values_to = "peringkat") %>%
  mutate(metrik = factor(metrik,
    levels = c("rank_absolut","rank_rasio"),
    labels = c("Jumlah absolut","Rasio per 10.000 pddk")))

warna_arah <- c("naik"="#0F6E56","stabil"="gray75","turun"="#993C1D")

g_slope <- ggplot(slope_long,
    aes(x = metrik, y = peringkat, group = nama_pendek, color = arah)) +
  geom_line(aes(linewidth = arah, alpha = arah)) +
  geom_point(size = 2.5) +
  geom_text_repel(
    data = slope_long %>% filter(metrik == "Jumlah absolut"),
    aes(label = paste0(peringkat, ". ", nama_pendek)),
    hjust = 1, direction = "y", nudge_x = -0.08,
    segment.size = 0.2, size = 2.6, max.overlaps = 38) +
  geom_text_repel(
    data = slope_long %>% filter(metrik == "Rasio per 10.000 pddk"),
    aes(label = paste0(peringkat, ". ", nama_pendek)),
    hjust = 0, direction = "y", nudge_x = 0.08,
    segment.size = 0.2, size = 2.6, max.overlaps = 38) +
  scale_y_reverse(breaks = c(1, 10, 20, 30, 38)) +
  scale_color_manual(values = warna_arah,
    labels = c("naik"="Naik > 3","stabil"="Stabil ±3","turun"="Turun > 3")) +
  scale_linewidth_manual(values = c("naik"=1.1,"stabil"=0.5,"turun"=1.1),
                         guide = "none") +
  scale_alpha_manual(values  = c("naik"=0.9,"stabil"=0.4,"turun"=0.9),
                     guide = "none") +
  scale_x_discrete(expand = expansion(add = c(1.8, 1.8))) +
  labs(title = "Perubahan Peringkat: Jumlah Absolut vs Rasio per 10.000 Penduduk",
       subtitle = "Hijau = naik peringkat setelah normalisasi | Merah = turun peringkat",
       x = NULL, y = "Peringkat (1 = terbaik)", color = NULL,
       caption = "Sumber: Data SPPG Nasional & BPS 2026") +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 12),
        axis.text.x = element_text(face = "bold", size = 11),
        legend.position = "bottom", panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(),
        plot.margin = margin(10, 20, 10, 20))

ggsave("output/figures/07b_slope_perubahan_peringkat.png", g_slope,
       width = 12, height = 14, dpi = 300, bg = "white")

cat("Scatter plot dan slope chart tersimpan di output/figures/\n")
