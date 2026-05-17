# Analisis Ketimpangan Distribusi Dapur SPPG di Indonesia

> Kode R untuk mereproduksi seluruh analisis dalam paper:
> **"Ketimpangan Distribusi Dapur Satuan Pelayanan Pemenuhan Gizi (SPPG) di Indonesia: Analisis Deskriptif dan Pengukuran Indeks Gini dengan Normalisasi Populasi"**

---

## Deskripsi

Repository ini berisi seluruh kode R yang digunakan untuk menganalisis distribusi 27.427 dapur SPPG (Satuan Pelayanan Pemenuhan Gizi) program Makan Bergizi Gratis (MBG) di seluruh Indonesia, mencakup 38 provinsi dan 498 kabupaten/kota.

Analisis mencakup:
- Statistik deskriptif distribusi SPPG per provinsi dan kabupaten/kota
- Pengukuran ketimpangan menggunakan Indeks Gini dan Lorenz Curve
- Normalisasi distribusi terhadap data populasi BPS 2026
- Visualisasi: bar chart, histogram, boxplot, Lorenz curve, scatter plot, slope chart, dan peta choropleth

**Temuan utama:**
- Gini jumlah absolut: **0,679** (sangat timpang)
- Gini rasio per 10.000 penduduk: **0,216** (rendah-sedang)
- Rasio tertinggi: NTB (1,39) | Terendah: Papua Pegunungan (0,087)

---

## Struktur Repository

```
sppg-analysis/
├── README.md
├── sppg-analysis.Rproj        ← buka ini di RStudio
├── .gitignore
│
├── R/
│   ├── 01_setup.R             ← install & load paket
│   ├── 02_cleaning.R          ← load dan bersihkan data
│   ├── 03_deskriptif.R        ← statistik deskriptif & agregasi
│   ├── 04_gini.R              ← Gini coefficient & Lorenz curve
│   ├── 05_normalisasi_bps.R   ← gabung populasi BPS, rasio per 10rb
│   ├── 06_visualisasi.R       ← semua grafik (bar, boxplot, histogram)
│   ├── 07_scatter_slope.R     ← scatter plot & slope chart peringkat
│   └── 08_peta_choropleth.R   ← peta Indonesia dengan sf & tmap
│
├── data/
│   ├── raw/
│   │   ├── Data_SPPG_Nasional.xlsx          ← data SPPG (tidak disertakan*)
│   │   └── Penduduk_BPS_Provinsi_2026.xlsx  ← data BPS (tidak disertakan*)
│   └── processed/
│       └── Data_SPPG_Populasi_Gabungan.xlsx ← data gabungan siap analisis
│
└── output/
    ├── figures/               ← semua grafik PNG (300 DPI)
    └── tables/                ← tabel CSV ringkasan
```

> *Data mentah tidak disertakan karena ukuran file. Lihat bagian **Data** di bawah untuk cara mendapatkannya.

---

## Cara Menggunakan

### 1. Clone repository

```bash
git clone https://github.com/USERNAME/sppg-analysis.git
cd sppg-analysis
```

### 2. Buka project di RStudio

Klik dua kali file `sppg-analysis.Rproj` — RStudio akan otomatis mengatur working directory ke folder ini.

### 3. Siapkan data

Unduh data dan simpan di folder `data/raw/`:

| File | Sumber | Keterangan |
|------|--------|------------|
| `Data_SPPG_Nasional.xlsx` | [Data SPPG Nasional](https://www.bgn.go.id) | 27.427 titik dapur SPPG |
| `Penduduk_BPS_Provinsi_2026.xlsx` | [BPS](https://www.bps.go.id) | Proyeksi penduduk 2026 per provinsi |

### 4. Jalankan analisis secara berurutan

```r
source("R/01_setup.R")          # install & load semua paket
source("R/02_cleaning.R")       # load dan bersihkan data
source("R/03_deskriptif.R")     # statistik deskriptif
source("R/04_gini.R")           # Gini & Lorenz curve
source("R/05_normalisasi_bps.R") # normalisasi populasi
source("R/06_visualisasi.R")    # grafik bar, histogram, boxplot
source("R/07_scatter_slope.R")  # scatter plot & slope chart
source("R/08_peta_choropleth.R") # peta choropleth Indonesia
```

Atau jalankan semuanya sekaligus:

```r
purrr::walk(list.files("R", full.names = TRUE), source)
```

Output grafik akan tersimpan di `output/figures/` dan tabel di `output/tables/`.

---

## Paket R yang Digunakan

| Paket | Versi | Fungsi |
|-------|-------|--------|
| `readxl` | ≥ 1.4 | Membaca file Excel |
| `dplyr` | ≥ 1.1 | Manipulasi data |
| `tidyr` | ≥ 1.3 | Reshape data |
| `stringr` | ≥ 1.5 | Manipulasi teks |
| `ggplot2` | ≥ 3.4 | Visualisasi |
| `scales` | ≥ 1.2 | Format angka di grafik |
| `ineq` | ≥ 0.2 | Gini coefficient & Lorenz curve |
| `ggrepel` | ≥ 0.9 | Label titik di scatter plot |
| `sf` | ≥ 1.0 | Analisis spasial & shapefile |
| `tmap` | ≥ 3.3 | Peta tematik |
| `geodata` | ≥ 0.5 | Download shapefile GADM |
| `stringdist` | ≥ 0.9 | Fuzzy string matching |

Semua paket diinstall otomatis saat menjalankan `R/01_setup.R`.

---

## Lingkungan Komputasi

```
R version  : 4.6.0
Platform   : Windows / macOS / Linux
RStudio    : 2024.x (direkomendasikan)
```

Untuk memastikan reprodusibilitas penuh, gunakan paket `renv`:

```r
install.packages("renv")
renv::restore()   # menginstall versi paket yang persis sama
```

---

## Sitasi

Jika Anda menggunakan kode atau data dalam penelitian Anda, mohon sitasi paper kami:

```
[Nama Penulis]. (2025). Ketimpangan Distribusi Dapur Satuan Pelayanan 
Pemenuhan Gizi (SPPG) di Indonesia: Analisis Deskriptif dan Pengukuran 
Indeks Gini dengan Normalisasi Populasi. [Nama Jurnal]. 
doi: [DOI akan diisi setelah publikasi]
```

---

## Lisensi

Kode dalam repository ini dilisensikan di bawah [MIT License](LICENSE).
Data BPS tunduk pada ketentuan penggunaan BPS. Data SPPG merupakan data publik dari pemerintah Indonesia.

---

## Kontak

Pertanyaan atau saran: [email@institusi.ac.id]  
Issues: silakan buka [GitHub Issues](https://github.com/USERNAME/sppg-analysis/issues)
