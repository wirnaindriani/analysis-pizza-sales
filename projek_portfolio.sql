-- PROYEK: Analisis Penjualan Pizza (MySQL 8)
-- Dataset: Pizza Place Sales (Maven Analytics)

USE pizza_db;

-- STUDI KASUS 1	: Dua menu dengan pendapatan terendah di tiap kategori
-- KEPUTUSAN		: menu mana yang dipromosikan, ditinjau harganya, atau dievaluasi

WITH kategori AS (
	SELECT
		pt.category AS kategori,
        pt.name AS nama_pizza,
        sum(od.quantity * p.price) AS pendapatan
	FROM order_details od 
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
),
urutan AS (
	SELECT
		kategori, nama_pizza, pendapatan,
        ROW_NUMBER() OVER(PARTITION BY kategori ORDER BY pendapatan ASC) AS peringkat
	FROM kategori
)
SELECT kategori, nama_pizza, pendapatan FROM urutan
WHERE peringkat <= 2
ORDER BY kategori, pendapatan;

-- WHAT: 		The Brie Carre Pizza (kategori Supreme) menjadi jenis pizza dengan 
-- 				pendapatan terendah, yaitu $11.588,50, sekitar 17% lebih rendah daripada
-- 				menu terendah berikutnya (The Green Garden Pizza, $13.955,75).
-- SO WHAT: 	Pizza ini menyumbang pendapatan paling kecil di antara seluruh menu,
-- 				tetapi penyebabnya belum diketahui: bisa karena jarang dibeli atau karena harganya 
-- 				rendah.
-- NOW WHAT: 	Uji coba paket bundling pizza ini dengan pizza terlaris di kategori Supreme
-- 				selama 1 bulan, dengan target kenaikan pendapatan pizza ini minimal 20%
-- 				dibanding bulan sebelum uji coba. Jika target tidak tercapai, pertimbangkan untuk
-- 				mengeluarkannya dari buku menu.


-- STUDI KASUS 2	: Tren pendapatan bulanan
-- KEPUTUSAN		: kapan stok bahan dinaikkan atau promo dipasang

WITH per_bulan AS (
	SELECT
		SUBSTR(o.date, 1, 7) AS bulan,
        SUM(od.quantity * p.price) AS pendapatan
	FROM orders o 
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY SUBSTR(o.date, 1, 7)
),
dasar AS (
	SELECT
		bulan,
		pendapatan,
        LAG(pendapatan) OVER(ORDER BY bulan) AS bulan_lalu
	FROM per_bulan
)
SELECT
	bulan,
    ROUND(pendapatan, 2) AS pendapatan,
    ROUND(bulan_lalu, 2) AS bulan_lalu,
    ROUND((pendapatan - bulan_lalu) * 100.0 / bulan_lalu, 2) AS persen_pertumbuhan,
    CASE 
		WHEN bulan_lalu IS NULL THEN '-'
        WHEN pendapatan < bulan_lalu THEN 'Turun'
        WHEN pendapatan > bulan_lalu THEN 'Naik'
        ELSE 'Tetap'
	END AS keterangan
FROM dasar
ORDER BY bulan;

-- INSIGHT
-- WHAT     : 	Pendapatan tumbuh paling tinggi pada November, yaitu naik 9,95% dibanding Oktober.
-- 				Pada Desember, pendapatan turun 8,09% dibanding November, yang merupakan penurunan
-- 				paling tajam sepanjang tahun.
-- SO WHAT  : 	Pola ini menunjukkan permintaan naik menjelang akhir tahun lalu melemah di Desember
-- 				(kemungkinan terkait musim liburan, tetapi data satu tahun belum cukup untuk
-- 				memastikannya). Artinya, stok perlu disesuaikan agar tidak kekurangan di November
-- 				dan tidak berlebih di Desember.
-- NOW WHAT : 	Siapkan tambahan stok bahan sekitar 10-20% dari stok Oktober menjelang November,
-- 				lalu kurangi kembali pada Desember. Ukur ketepatannya dengan melihat apakah ada
-- 				bahan yang habis sebelum akhir bulan atau tersisa terlalu banyak.


-- STUDI KASUS 3	: Performa jumlah terjual dan pendapatan per ukuran pizza
-- KEPUTUSAN		: Ukuran mana yg diprioritaskan dan ukuran mana yg perlu ditinjau ulang

SELECT
	p.size AS ukuran,
    count(distinct p.pizza_type_id) AS jumlah_jenis_pizza,
    sum(od.quantity) AS total_terjual,
    round(sum(od.quantity * p.price), 2) AS pendapatan
FROM pizzas p
LEFT JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY pendapatan DESC;

-- INSIGHT
-- WHAT   	 : 	Pizza ukuran L memiliki jumlah terjual tertinggi (18.956 pizza)
-- 				dan pendapatan tertinggi ($375.318,70). Ukuran XL dan XXL menghasilkan
-- 				pendapatan terendah, yaitu $14.076 dan $1.007.
-- SO WHAT 	 : 	Ukuran L tersedia di 32 jenis pizza, sedangkan XL dan XXL masing-masing hanya
-- 				tersedia di satu jenis. Karena itu, tingginya penjualan L kemungkinan dipengaruhi
-- 				oleh banyaknya pilihan, dan rendahnya pendapatan XL dan XXL belum tentu berarti
-- 				kurang diminati. 
-- NOW WHAT  : 	Uji coba menambahkan ukuran XL pada 2-3 jenis pizza terlaris selama 1 bulan.
-- 				Uji coba dianggap berhasil jika ukuran XL terjual minimal 25 pizza per jenis,
-- 				dan total pizza terjual dari jenis tersebut (semua ukuran) lebih tinggi daripada
-- 				bulan sebelum uji coba.


-- STUDI KASUS 4	: Pada jam berapa toko tergolong sepi, normal, dan ramai?
-- KEPUTUSAN		: Kapan staf ditambah dan kapan promo dipasang

WITH per_jam AS (
	SELECT
		hour(o.time) AS jam,
		count(distinct o.order_id) AS jumlah_order,
        sum(od.quantity * p.price) AS pendapatan
	FROM orders o 
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY hour(o.time)
)
SELECT 
	jam, 
    jumlah_order,
    round(avg(jumlah_order) over (), 1) AS rata_order_per_jam,
    round(pendapatan, 2) AS pendapatan,
    CASE 
		WHEN jumlah_order < 0.7 * avg(jumlah_order) over () THEN 'Sepi'
        WHEN jumlah_order > 1.3 * avg(jumlah_order) over () THEN 'Ramai'
        ELSE 'Normal'
	END AS keterangan
FROM per_jam
ORDER BY jam ASC;

-- INSIGHT
-- WHAT     : 	Dengan rata-rata 1.423 order per jam, toko tergolong sepi pada jam 09-10 dan 22-23
-- 				(di bawah 70% dari rata-rata), normal pada jam 11, 14-15, dan 20-21, serta ramai
-- 				pada jam 12-13 dan 16-19 (di atas 130% dari rata-rata). Puncak tertinggi terjadi
-- 				pada jam 12 dengan 2.520 order.
-- SO WHAT  : 	Ada dua waktu puncak, yaitu makan siang (2 jam) dan sore hingga malam (4 jam),
-- 				sedangkan jam buka dan jam tutup relatif sepi, kemungkinan karena pelanggan jarang
-- 				memesan pada jam tersebut. Artinya, kebutuhan staf dan bahan paling besar pada
-- 				jam 12-13 dan 16-19.
-- NOW WHAT : 	Tambah 2 staf pada jam 16-19 selama 1 bulan, lalu pantau apakah antrean atau
-- 				waktu tunggu pesanan berkurang. Uji coba promo paket hemat pada jam sepi
-- 				(09-10 dan 22-23) selama 1 bulan. Promo dianggap berhasil jika jumlah order
-- 				di jam tersebut naik minimal 10% dibanding bulan sebelum uji coba.


-- STUDI KASUS 5	: 	Berapa jenis pizza yang dibutuhkan untuk mencapai 80% pendapatan, 
-- 						dan menu mana saja?
-- KEPUTUSAN		: 	Menu mana yang wajib selalu tersedia (menu inti) dan menu mana
-- 						yang perlu ditinjau

WITH per_jenis AS (
	SELECT
		pt.pizza_type_id,
		pt.name AS nama_pizza,
		SUM(od.quantity * p.price) AS pendapatan
	FROM order_details od
	JOIN pizzas p ON od.pizza_id = p.pizza_id
	JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
	GROUP BY pt.pizza_type_id, pt.name
),
dasar AS (
	SELECT
		nama_pizza,
		pendapatan,
		SUM(pendapatan) OVER (ORDER BY pendapatan DESC, nama_pizza) AS kumulatif,
		SUM(pendapatan) OVER () AS total
	FROM per_jenis
)
SELECT
	ROW_NUMBER() OVER (ORDER BY pendapatan DESC, nama_pizza) AS no,
	nama_pizza,
	ROUND(pendapatan, 2) AS pendapatan,
	ROUND(kumulatif * 100.0 / total, 1) AS persen_kumulatif
FROM dasar
WHERE (kumulatif - pendapatan) * 100.0 / total < 80
ORDER BY pendapatan DESC, nama_pizza;

-- INSIGHT
-- WHAT     : 22 dari 32 jenis pizza (sekitar 69%) dibutuhkan untuk mencapai 80% pendapatan.
--            Penyumbang terbesar adalah The Thai Chicken Pizza dengan $43.434, atau 5,3% dari total.
-- SO WHAT  : Pendapatan toko tersebar cukup merata, bukan bertumpu pada segelintir menu,
--            sehingga sebagian besar menu berperan penting. Hanya 10 menu sisanya
--            (sekitar 31%) yang menyumbang kurang lebih 20% pendapatan, jadi evaluasi menu
--            cukup difokuskan pada 10 menu tersebut.
-- NOW WHAT : Jaga stok 22 menu inti agar tidak kosong. Uji coba promo pada 10 menu sisanya
--            selama 1 bulan. Jika jumlah terjualnya tidak naik minimal 10% dibanding bulan
--            sebelumnya, pertimbangkan untuk mengeluarkan menu dengan pendapatan terendah
--            dari buku menu.