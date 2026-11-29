-- ==============================================================
-- MODUL 9      : AGREGASI & LAPORAN RINGKASAN (MILESTONE PROYEK 9)
-- Database     : perpus_124
-- Mahasiswa    : Daffa Bima Perdana
-- NIM          : 25430124  
-- ==============================================================

USE perpus_124;

-- Aktifkan mode ketat ONLY_FULL_GROUP_BY sesuai syarat Modul 9
SET SESSION sql_mode = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION';

-- --------------------------------------------------------------
-- LAPORAN 1 (KI-01): Ringkasan Omzet & Jumlah Transaksi Bulanan
-- --------------------------------------------------------------
        SELECT
            DATE_FORMAT(pm.tanggal_pinjam, '%Y-%m') AS bulan,
            COUNT(DISTINCT pm.id_peminjaman) AS jumlah_peminjaman,
            COUNT(DISTINCT pm.id_anggota) AS anggota_unik,
            COUNT(pm.id_buku) AS total_buku_dipinjam,
            SUM(COALESCE(pm.denda, 0)) AS total_denda,
            ROUND(AVG(COALESCE(pm.denda, 0)), 2) AS rata_rata_denda
        FROM peminjaman pm
        GROUP BY DATE_FORMAT(pm.tanggal_pinjam, '%Y-%m')
        ORDER BY bulan ASC;

-- --------------------------------------------------------------
-- LAPORAN 2 (KI-02): Performa Penjualan per Kategori Barang (HAVING)
-- --------------------------------------------------------------
        SELECT
            k.nama_kategori,
            COUNT(DISTINCT pm.id_peminjaman) AS frekuensi_peminjaman,
            COUNT(pm.id_buku) AS total_buku_dipinjam,
            SUM(COALESCE(pm.denda, 0)) AS total_denda_kategori
        FROM kategori k
        JOIN buku b ON k.id_kategori = b.id_kategori
        JOIN peminjaman pm ON b.id_buku = pm.id_buku
        GROUP BY k.nama_kategori
        HAVING SUM(COALESCE(pm.denda, 0)) > 10000
        ORDER BY total_denda_kategori DESC;

-- --------------------------------------------------------------
-- LAPORAN 3 (KI-03): Omzet per Kategori per Bulan (WITH ROLLUP)
-- Menggunakan subquery agar lolos mode ketat ONLY_FULL_GROUP_BY
-- --------------------------------------------------------------
        SELECT
            COALESCE(nama_kategori, '=== GRAND TOTAL ===') AS nama_kategori,
            COALESCE(bulan, '-- Subtotal Kategori --') AS bulan,
            COUNT(id_peminjaman) AS total_peminjaman,
            SUM(denda) AS total_denda
        FROM (
            SELECT
                k.nama_kategori,
                DATE_FORMAT(pm.tanggal_pinjam, '%Y-%m') AS bulan,
                COALESCE(pm.denda, 0) AS denda,
                pm.id_peminjaman
            FROM peminjaman pm
            JOIN buku b ON pm.id_buku = b.id_buku
            JOIN kategori k ON b.id_kategori = k.id_kategori
        ) AS rekap_peminjaman
        GROUP BY nama_kategori, bulan WITH ROLLUP;

-- --------------------------------------------------------------
-- LAPORAN 4 (KI-04): Evaluasi Kinerja Petugas perpustakaan
-- --------------------------------------------------------------

        SELECT
            pt.id_petugas,
            pt.nama_petugas,
            pt.jabatan,
            COUNT(DISTINCT pm.id_peminjaman) AS jumlah_peminjaman,
            COALESCE(SUM(pm.denda), 0) AS total_denda
        FROM petugas pt
        LEFT JOIN peminjaman pm ON pt.id_petugas = pm.id_petugas
        GROUP BY pt.id_petugas, pt.nama_petugas, pt.jabatan
        ORDER BY total_denda DESC, jumlah_peminjaman DESC;

-- --------------------------------------------------------------
-- LAPORAN 5 (KI-05): Ringkasan Status buku hilang atau kembali (HAVING)
-- --------------------------------------------------------------

        SELECT
            status_peminjaman,
            COUNT(id_peminjaman) AS jumlah_peminjaman,
            MIN(denda) AS denda_terkecil,
            MAX(denda) AS denda_terbesar,
            SUM(denda) AS total_denda
        FROM peminjaman
        WHERE denda > 0
        GROUP BY status_peminjaman
        HAVING COUNT(id_peminjaman) >= 2
        ORDER BY total_denda DESC;