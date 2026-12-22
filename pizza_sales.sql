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
