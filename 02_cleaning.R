# ============================================================
#  02_cleaning.R
#  Load data mentah dan bersihkan
#  Input : data/raw/Data_SPPG_Nasional.xlsx
#  Output: objek `df` di Environment
# ============================================================

library(readxl); library(dplyr); library(tidyr); library(stringr)

# ── Load data SPPG ────────────────────────────────────────
df <- read_excel("data/raw/Data_SPPG_Nasional.xlsx")

# Rename kolom
df <- df %>%
  rename(
    no        = `No`,
    provinsi  = `Provinsi SPPG`,
    kabkota   = `Kab./Kota SPPG`,
    kecamatan = `Kecamatan SPPG`,
    kelurahan = `Kelurahan/Desa SPPG`,
    alamat    = `Alamat SPPG`,
    nama_sppg = `Nama SPPG`,
    link      = `Link Sumber`,
    lat       = `Latitude`,
    lon       = `Longitude`
  )

# Standarisasi teks
df <- df %>%
  mutate(
    provinsi  = str_squish(str_to_upper(provinsi)),
    kabkota   = str_squish(str_to_upper(kabkota)),
    kecamatan = str_squish(str_to_upper(kecamatan)),
    # Perbaiki "P A P U A" → "PAPUA"
    provinsi  = ifelse(str_detect(provinsi, "^P A P U A"), "PAPUA", provinsi)
  )

cat("Data SPPG dimuat:", nrow(df), "baris,", ncol(df), "kolom\n")
cat("Provinsi unik   :", n_distinct(df$provinsi), "\n")
cat("Kab/kota unik   :", n_distinct(df$kabkota), "\n")
