# ============================================================
#  01_setup.R
#  Install dan load semua paket yang dibutuhkan
#  Jalankan sekali sebelum skrip lainnya
# ============================================================

paket_dibutuhkan <- c(
  "readxl", "dplyr", "tidyr", "stringr",
  "ggplot2", "scales", "ineq", "ggrepel",
  "sf", "tmap", "geodata", "stringdist"
)

paket_belum_install <- paket_dibutuhkan[
  !paket_dibutuhkan %in% installed.packages()[, "Package"]
]

if (length(paket_belum_install) > 0) {
  cat("Menginstall paket:", paste(paket_belum_install, collapse = ", "), "\n")
  install.packages(paket_belum_install)
}

invisible(lapply(paket_dibutuhkan, library, character.only = TRUE))
cat("Semua paket berhasil dimuat.\n")
cat("R version:", R.version$major, ".", R.version$minor, "\n")
