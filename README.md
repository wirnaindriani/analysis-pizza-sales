Analisis Penjualan Pizza (MySQL 8 & Power BI)
![Dashboard Analisis Penjualan Pizza](dashboard_pizza.png)


Repositori ini berisi eksplorasi data transaksi penjualan selama satu tahun menggunakan dataset Pizza Place Sales dari Maven Analytics. Fokus utama analisis ini adalah menjawab lima pertanyaan operasional seputar evaluasi menu, perencanaan stok bulanan, varian ukuran, serta penjadwalan staf.

Ringkasan Temuan Utama

• Fokus Menu (Pareto 80/20): 22 dari 32 jenis pizza (sekitar 69%) menyumbang 80% total pendapatan. Artinya, evaluasi dan efisiensi menu bisa difokuskan pada 10 menu terbawah.
• Peluang Varian Ukuran: Ukuran Large (L) mendominasi penjualan ($375.318,70). Sementara itu, ukuran XL dan XXL masing-masing hanya tersedia untuk 1 jenis menu, sehingga masih ada ruang untuk menguji coba ukuran XL pada menu-menu terlaris.
• Pola Jam Operasional: Toko memiliki jam puncak yang jelas di waktu makan siang (12.00–13.00) dan sore hingga malam (16.00–19.00), serta jam sepi di pagi hari (09.00–10.00) dan jelang tutup (22.00–23.00).
• Fluktuasi Stok Bulanan: Permintaan naik paling tinggi di bulan November (+9,95%) lalu turun tajam di Desember (-8,09%), sehingga pengadaan bahan baku perlu disesuaikan agar tidak terjadi kekurangan maupun sisa stok berlebih.

Pendekatan Teknis (SQL)

Seluruh kueri ditulis menggunakan MySQL 8 dengan memanfaatkan:
• CTE (WITH) untuk memecah logika kueri yang kompleks agar mudah dibaca.
• Window Functions (ROW_NUMBER(), LAG(), SUM() OVER(), AVG() OVER()) untuk pemeringkatan per kategori, perhitungan pertumbuhan bulanan (MoM), dan analisis kumulatif Pareto.
• Conditional Logic (CASE WHEN) untuk mengelompokkan performa penjualan bulanan dan tingkat keramaian per jam.

Detail Analisis & Rekomendasi


1. Evaluasi Menu dengan Pendapatan Terendah per Kategori

• Latar Belakang: Mengidentifikasi menu dengan performa paling rendah di tiap kategori untuk menentukan langkah promosi atau evaluasi menu.
• Hasil Analisis: The Brie Carre Pizza (kategori Supreme) mencatat pendapatan paling kecil secara keseluruhan ($11.588,50), terpaut sekitar 17% di bawah menu terendah berikutnya (The Green Garden Pizza, $13.955,75).
• Saran Tindakan: Lakukan uji coba paket bundling antara The Brie Carre Pizza dengan salah satu menu terlaris di kategori Supreme selama 1 bulan. Jika pendapatan menu ini tidak naik minimal 20% dibanding bulan sebelumnya, pertimbangkan untuk menghapusnya dari daftar menu.

2. Tren Pendapatan Bulanan & Perencanaan Stok

• Latar Belakang: Membantu menentukan waktu penambahan stok bahan baku dan momen yang tepat untuk menjalankan promo bulanan.
• Hasil Analisis: Lonjakan pendapatan tertinggi terjadi pada November (+9,95% dari Oktober), namun langsung diikuti penurunan paling tajam pada Desember (-8,09% dari November).
• Saran Tindakan: Tambah alokasi stok bahan baku sekitar 10–20% dari baseline Oktober untuk menghadapi lonjakan di November, lalu turunkan kembali di Desember guna menekan risiko bahan baku terbuang (waste).

3. Kontribusi Penjualan Berdasarkan Ukuran Pizza

• Latar Belakang: Melihat ukuran pizza yang paling diminati pelanggan serta peluang ekspansi varian ukuran.
• Hasil Analisis: Ukuran L menjadi penyumbang pendapatan terbesar (18.956 unit; $375.318,70), sedangkan XL ($14.076) dan XXL ($1.007) berada di posisi terbawah. Namun, ukuran L tersedia di seluruh 31 jenis pizza, sementara XL dan XXL masing-masing hanya ada di 1 jenis menu—jadi rendahnya angka penjualan tersebut lebih dipengaruhi keterbatasan pilihan.
• Saran Tindakan: Uji coba penambahan varian ukuran XL pada 2–3 menu pizza terlaris selama 1 bulan. Keberhasilan uji coba dapat diukur jika ukuran XL terjual minimal 25 unit per menu dan total pendapatan keseluruhan dari menu tersebut ikut meningkat.

4. Analisis Jam Ramai untuk Penjadwalan Staf & Promo

• Latar Belakang: Mengatur pembagian shift dapur/kasir dan menentukan jam tayang promo yang efektif.
• Hasil Analisis: Dengan rata-rata 1.423 pesanan per jam, jam operasional terbagi menjadi:
	• Ramai (>130% rata-rata): Pukul 12.00–13.00 dan 16.00–19.00 (puncak pada pukul 12.00 dengan 2.520 pesanan).
	• Normal: Pukul 11.00, 14.00–15.00, dan 20.00–21.00.
	• Sepi (<70% rata-rata): Pukul 09.00–10.00 dan 22.00–23.00.
• Saran Tindakan: Tambah 2 staf operasional pada shift sore (16.00–19.00) selama 1 bulan untuk menjaga kecepatan layanan. Di sisi lain, jalankan promo khusus jam sepi (09.00–10.00 dan 22.00–23.00) dengan target kenaikan volume pesanan minimal 10%.

5. Analisis Pareto (80/20) Kontribusi Menu

• Latar Belakang: Memetakan menu inti yang wajib dijaga ketersediaan stoknya dan menu yang perlu dievaluasi.
• Hasil Analisis: Sebanyak 22 dari 32 jenis pizza (~69%) berkontribusi terhadap 80% total pendapatan, dipimpin oleh The Thai Chicken Pizza ($43.434 atau 5,3% dari total omzet).
• Saran Tindakan: Prioritaskan ketersediaan bahan baku untuk 22 menu utama agar tidak terjadi stockout. Sementara itu, jalankan promosi terarah untuk 10 menu terbawah selama 1 bulan; menu dengan pendapatan terendah yang gagal tumbuh minimal 10% dapat dievaluasi untuk dihapus.

File dalam Repositori

• projek_portfolio.sql: Kumpulan kueri MySQL 8 beserta komentar analisis untuk kelima studi kasus di atas.
