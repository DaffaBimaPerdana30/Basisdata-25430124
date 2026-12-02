-- ==============================================================
-- MODUL 10     : Skrip Kueri Relasional (JOIN) & LAPORAN RINGKASAN (MILESTONE PROYEK 10)
-- Database     : perpus_124
-- Mahasiswa    : Daffa Bima Perdana
-- NIM          : 25430124  
-- ==============================================================


USE perpus_124;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- [KI-01] INNER JOIN 2 Tabel: Laporan Denda per Transaksi Peminjaman
SELECT pm.id_peminjaman, DATE_FORMAT(pm.tanggal_pinjam, '%d-%m-%Y') AS tanggal,
       COALESCE(SUM(pm.denda), 0) AS total_denda
FROM peminjaman pm
INNER JOIN buku b ON b.id_buku = pm.id_buku
GROUP BY pm.id_peminjaman, pm.tanggal_pinjam
ORDER BY pm.tanggal_pinjam ASC;

-- [KI-02] INNER JOIN 2 Tabel + Agregasi: laporan 5 buku terlaris atau paling sering dipinjam
SELECT b.id_buku, b.judul_buku, k.nama_kategori,
       COUNT(pm.id_peminjaman) AS total_dipinjam
FROM buku b
INNER JOIN kategori k ON k.id_kategori = b.id_kategori
INNER JOIN peminjaman pm ON pm.id_buku = b.id_buku
GROUP BY b.id_buku, b.judul_buku, k.nama_kategori
ORDER BY total_dipinjam DESC
LIMIT 5;

-- [KI-03] INNER JOIN 3 Tabel: Rekapitulasi Jumlah Peminjaman dan Akumulasi Denda anggota Aktif
SELECT a.id_anggota, a.nama_anggota,
       COUNT(pm.id_peminjaman) AS jumlah_peminjaman,
       COALESCE(SUM(pm.denda), 0) AS total_denda
FROM anggota a
INNER JOIN peminjaman pm ON pm.id_anggota = a.id_anggota
INNER JOIN buku b ON b.id_buku = pm.id_buku
GROUP BY a.id_anggota, a.nama_anggota
ORDER BY total_denda DESC, jumlah_peminjaman DESC;

-- [KI-04] LEFT JOIN (Kasus Data Tanpa Pasangan): Menampilkan daftar anggota yang belum pernah meminjam
SELECT a.id_anggota, a.nama_anggota, a.email,
       COUNT(pm.id_peminjaman) AS jumlah_peminjaman
FROM anggota a
LEFT JOIN peminjaman pm ON pm.id_anggota = a.id_anggota
GROUP BY a.id_anggota, a.nama_anggota, a.email
HAVING COUNT(pm.id_peminjaman) = 0;

-- [KI-05] INNER JOIN 4 Tabel: Rincian peminjaman, anggota, buku, dan petugas
SELECT pm.id_peminjaman, a.nama_anggota, b.judul_buku,
       pt.nama_petugas, pt.jabatan,
       pm.status_peminjaman, pm.denda
FROM peminjaman pm
INNER JOIN anggota a ON a.id_anggota = pm.id_anggota
INNER JOIN buku b ON b.id_buku = pm.id_buku
INNER JOIN petugas pt ON pt.id_petugas = pm.id_petugas
ORDER BY pm.tanggal_pinjam ASC;
