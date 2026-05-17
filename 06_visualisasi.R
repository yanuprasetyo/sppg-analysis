# ============================================================
#  06_visualisasi.R
#  Bar chart, histogram, boxplot
#  Input : per_provinsi, per_kabkota, data_bersih
# ============================================================

library(ggplot2); library(scales); library(dplyr)

tema <- theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(color = "gray40"),
        plot.caption  = element_text(color = "gray50", size = 9),
        panel.grid.minor = element_blank())

# Grafik 1: Bar chart jumlah SPPG per provinsi
g1 <- ggplot(per_provinsi,
       aes(x = reorder(provinsi, jumlah_sppg), y = jumlah_sppg)) +
  geom_col(fill = "#2E75B6", width = 0.7) +
  geom_text(aes(label = format(jumlah_sppg, big.mark = ".")),
            hjust = -0.1, size = 2.8) +
  coord_flip() +
  scale_y_continuous(labels = comma_format(big.mark = "."),
                     expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Jumlah Dapur SPPG per Provinsi",
       subtitle = paste0("Total: ",
         format(sum(per_provinsi$jumlah_sppg), big.mark = "."),
         " dapur di 38 provinsi"),
       x = NULL, y = "Jumlah SPPG",
       caption = "Sumber: Data SPPG Nasional") +
  tema

ggsave("output/figures/06a_bar_sppg_per_provinsi.png", g1,
       width = 10, height = 12, dpi = 300, bg = "white")

# Grafik 2: Bar chart rasio per provinsi
g2 <- ggplot(data_bersih,
       aes(x = reorder(provinsi, rasio_per_10rb), y = rasio_per_10rb)) +
  geom_col(fill = "#2E75B6", width = 0.7) +
  geom_text(aes(label = round(rasio_per_10rb, 2)),
            hjust = -0.1, size = 2.8) +
  coord_flip() +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +
  labs(title = "Rasio Dapur SPPG per 10.000 Penduduk per Provinsi",
       subtitle = "Normalisasi terhadap proyeksi penduduk 2026 (BPS)",
       x = NULL, y = "SPPG per 10.000 penduduk",
       caption = "Sumber: Data SPPG Nasional & BPS 2026") +
  tema

ggsave("output/figures/06b_bar_rasio_per_provinsi.png", g2,
       width = 10, height = 12, dpi = 300, bg = "white")

# Grafik 3: Histogram distribusi kab/kota
g3 <- ggplot(per_kabkota, aes(x = jumlah_sppg)) +
  geom_histogram(binwidth = 15, fill = "#2E75B6",
                 color = "white", alpha = 0.85) +
  geom_vline(xintercept = median(per_kabkota$jumlah_sppg),
             color = "#C00000", linetype = "dashed", linewidth = 1) +
  annotate("text",
           x = median(per_kabkota$jumlah_sppg) + 20, y = Inf, vjust = 2,
           label = paste0("Median = ", median(per_kabkota$jumlah_sppg)),
           color = "#C00000", size = 3.5) +
  scale_x_continuous(labels = comma_format(big.mark = ".")) +
  labs(title = "Distribusi Jumlah SPPG per Kabupaten/Kota",
       subtitle = "Mayoritas kab/kota memiliki jumlah SPPG yang rendah",
       x = "Jumlah SPPG", y = "Jumlah kab/kota",
       caption = "Sumber: Data SPPG Nasional") +
  tema

ggsave("output/figures/06c_histogram_kabkota.png", g3,
       width = 9, height = 6, dpi = 300, bg = "white")

# Grafik 4: Boxplot top 10 provinsi
top10 <- per_provinsi %>% slice(1:10) %>% pull(provinsi)
g4 <- per_kabkota %>%
  filter(provinsi %in% top10) %>%
  ggplot(aes(x = reorder(provinsi, jumlah_sppg, FUN = median),
             y = jumlah_sppg)) +
  geom_boxplot(fill = "#BDD7EE", color = "#2E75B6",
               outlier.color = "#C00000", outlier.size = 1.5) +
  coord_flip() +
  labs(title = "Sebaran SPPG per Kab/Kota (10 Provinsi Terbanyak)",
       subtitle = "Titik merah = outlier",
       x = NULL, y = "Jumlah SPPG per kab/kota",
       caption = "Sumber: Data SPPG Nasional") +
  tema

ggsave("output/figures/06d_boxplot_top10.png", g4,
       width = 10, height = 7, dpi = 300, bg = "white")

cat("Semua grafik visualisasi tersimpan di output/figures/\n")
