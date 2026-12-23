# Analisis Penjualan Pizza (MySQL 8 & Power BI)

![Dashboard Analisis Penjualan Pizza](dashboard_pizza.png)

Proyek ini menganalisis transaksi satu tahun penuh dari dataset **Pizza Place Sales** (Maven Analytics). Saya ingin tahu menu mana yang perlu dijaga, menu mana yang layak dievaluasi, kapan stok perlu ditambah, dan jam berapa toko butuh staf lebih banyak. Datanya saya olah dengan SQL, lalu saya tampilkan di dashboard Power BI.

## Angka Utama

| Total omzet | Total pesanan | Jumlah menu | Periode data |
|---|---|---|---|
| $ | [isi] | 32 | [isi, mis. Januari - Desember 2015] |

## Isi Repositori

| File | Keterangan |
|---|---|
| `pizza_sales.sql` | Semua kueri analisis (MySQL 8) |
| `dashboard.pbix` | Dashboard Power BI |
| `dashboard_pizza.png` | Tangkapan layar dashboard |

## Cara Menjalankan

1. Unduh dataset **Pizza Place Sales** dari Maven Analytics Data Playground: [isi link dataset].
2. Buat database baru di MySQL 8, lalu impor keempat file CSV (`orders`, `order_details`, `pizzas`, `pizza_types`) ke tabel dengan nama yang sama.
3. Jalankan `pizza_sales.sql`. Tiap analisis dipisah dengan komentar, jadi bisa dijalankan satu per satu. [Sesuaikan kalau urutannya berbeda.]
4. Buka `dashboard.pbix` dengan Power BI Desktop (versi [isi]). Kalau sumber datanya minta diarahkan ulang, pilih server dan database MySQL yang tadi dibuat.

## Alat yang Dipakai

- **MySQL 8**: CTE (`WITH`), window function (`ROW_NUMBER()`, `LAG()`, `SUM() OVER()`, `AVG() OVER()`), dan `CASE WHEN`
- **Power BI**: visualisasi dan dashboard

## Temuan Singkat

- Omzet tersebar cukup merata. Dibutuhkan 22 dari 32 menu (sekitar 69%) untuk mencapai 80% omzet.
- Ukuran L paling laku. Ukuran XL dan XXL terlihat kecil karena hanya tersedia di 1 menu.
- Jam ramai ada di 12.00-13.00 dan 16.00-19.00. Jam sepi ada di 09.00-10.00 dan 22.00-23.00.
- Pendapatan naik paling tinggi di November (+9,95%), lalu turun paling tajam di Desember (-8,09%).

> **Catatan soal angka target.** Angka seperti "naik minimal 20%", "tambah 2 staf", atau "minimal 25 unit" di bawah adalah patokan awal untuk uji coba, bukan hasil hitungan dari data. Nilainya perlu disesuaikan dengan biaya dan kapasitas toko yang sebenarnya.

## Detail Analisis

### 1. Menu dengan pendapatan terendah di tiap kategori

**Pertanyaan:** menu mana yang paling lemah di masing-masing kategori?

**Hasil:** The Brie Carre Pizza (kategori Supreme) punya pendapatan paling kecil dari semua menu, yaitu US$11.588,50. Angkanya sekitar 17% di bawah menu terendah berikutnya, The Green Garden Pizza (US$13.955,75).

**Saran:** coba bundling The Brie Carre dengan salah satu menu terlaris di kategori Supreme selama 1 bulan. Kalau pendapatannya tidak naik minimal 20% dari bulan sebelumnya, menu ini bisa dipertimbangkan untuk dihapus.

### 2. Tren pendapatan bulanan dan perencanaan stok

**Pertanyaan:** kapan stok bahan baku perlu ditambah, dan kapan promo paling pas dijalankan?

**Hasil:** pendapatan naik paling tinggi di November (+9,95% dari Oktober), lalu turun paling tajam di Desember (-8,09% dari November).

**Saran:** naikkan stok bahan baku sekitar 10-20% dari level Oktober untuk November, lalu turunkan lagi di Desember supaya bahan tidak terbuang.

### 3. Kontribusi penjualan per ukuran pizza

**Pertanyaan:** ukuran apa yang paling diminati, dan apakah ada peluang menambah varian ukuran?

**Hasil:** ukuran L menyumbang pendapatan terbesar (18.956 unit, US$375.318,70). XL (US$14.076) dan XXL (US$1.007) paling kecil. Tapi ukuran L tersedia di 31 menu, sedangkan XL dan XXL hanya ada di 1 menu. Jadi angka rendah itu lebih dipengaruhi sedikitnya pilihan, belum tentu karena pelanggan tidak mau.

**Saran:** uji coba ukuran XL di 2-3 menu terlaris selama 1 bulan. Uji coba dianggap berhasil kalau XL terjual minimal 25 unit per menu dan total pendapatan menu tersebut ikut naik.

### 4. Jam ramai untuk penjadwalan staf dan promo

**Pertanyaan:** jam berapa toko paling ramai dan paling sepi?

**Hasil:** rata-rata ada 1.423 pesanan per jam. Jam dikelompokkan menjadi:
- **Ramai** (di atas 130% rata-rata): 12.00-13.00 dan 16.00-19.00. Puncaknya jam 12.00 dengan 2.520 pesanan.
- **Normal:** 11.00, 14.00-15.00, dan 20.00-21.00.
- **Sepi** (di bawah 70% rata-rata): 09.00-10.00 dan 22.00-23.00.

**Saran:** tambah 2 staf di shift sore (16.00-19.00) selama 1 bulan untuk menjaga kecepatan layanan. Di jam sepi, jalankan promo dengan target kenaikan pesanan minimal 10%.

### 5. Sebaran kontribusi menu (analisis Pareto)

**Pertanyaan:** menu mana yang wajib dijaga stoknya, dan mana yang perlu dievaluasi?

**Hasil:** pola ini **bukan** 80/20 klasik. Untuk mencapai 80% omzet dibutuhkan 22 dari 32 menu (sekitar 69%), jadi omzet tersebar cukup merata dan tidak ada segelintir menu yang mendominasi. Menu terbesar, The Thai Chicken Pizza, menyumbang US$43.434 (5,3% dari total omzet).

**Saran:** utamakan ketersediaan bahan untuk 22 menu utama supaya tidak kehabisan stok. Untuk 10 menu terbawah, jalankan promo terarah selama 1 bulan. Menu yang tetap tidak tumbuh minimal 10% bisa dievaluasi untuk dihapus.

## Keterbatasan

- Data hanya mencakup satu tahun dan satu toko, jadi pola musiman belum bisa dipastikan berulang.
- Dataset tidak memuat biaya bahan atau gaji staf, sehingga saran di atas belum bisa dihitung untung-ruginya.
