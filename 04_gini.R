# ============================================================
#  04_gini.R
#  Gini coefficient dan Lorenz Curve (jumlah absolut)
#  Input : per_kabkota (dari 03_deskriptif.R)
#  Output: gini_nasional, grafik Lorenz curve
# ============================================================

library(ineq); library(ggplot2); library(scales)

dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)

gini_nasional <- Gini(per_kabkota$jumlah_sppg)
cat("==================================================\n")
cat("Gini coefficient (absolut, antar kab/kota):", round(gini_nasional, 4), "\n")
cat("==================================================\n")

# Gini per provinsi
gini_per_provinsi <- per_kabkota %>%
  group_by(provinsi) %>%
  filter(n() > 1) %>%
  summarise(gini = round(Gini(jumlah_sppg), 4), .groups = "drop") %>%
  arrange(desc(gini))

# Lorenz Curve
lc    <- Lc(per_kabkota$jumlah_sppg)
lc_df <- data.frame(p = lc$p, L = lc$L)

g_lorenz <- ggplot(lc_df, aes(x = p, y = L)) +
  geom_line(color = "#185FA5", linewidth = 1.2) +
  geom_abline(slope = 1, intercept = 0,
              linetype = "dashed", color = "gray60", linewidth = 0.8) +
  annotate("text", x = 0.6, y = 0.18,
           label = paste0("Gini = ", round(gini_nasional, 3)),
           size = 5, color = "#185FA5", fontface = "bold") +
  scale_x_continuous(labels = percent_format()) +
  scale_y_continuous(labels = percent_format()) +
  labs(
    title   = "Lorenz Curve — Ketimpangan Distribusi SPPG",
    subtitle = "Antar kabupaten/kota se-Indonesia (jumlah absolut)",
    x = "Kumulatif % kabupaten/kota",
    y = "Kumulatif % jumlah SPPG",
    caption = "Sumber: Data SPPG Nasional"
  ) +
  theme_minimal(base_size = 11) +
  theme(plot.title = element_text(face = "bold"),
        panel.grid.minor = element_blank())

ggsave("output/figures/04_lorenz_curve_absolut.png", g_lorenz,
       width = 8, height = 7, dpi = 300, bg = "white")
cat("Grafik Lorenz curve tersimpan.\n")
