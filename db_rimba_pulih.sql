-- ============================================================
-- TUGAS BESAR RL315 - BASIS DATA
-- Sistem Informasi Pusat Rehabilitasi Satwa Liar "Rimba Pulih"
-- Kelompok 9:
-- 1. Rafah Fajri Juwaeni (2506030)
-- 2. Damara (2503586)
-- 3. Jeffry Maulana Abdurrahman (2502174)
-- ============================================================

DROP DATABASE IF EXISTS db_rimba_pulih;
CREATE DATABASE db_rimba_pulih;
USE db_rimba_pulih;

-- ============================================================
-- 1. PEMBUATAN TABEL (DDL)
-- ============================================================

-- KS-01: Tabel spesies
CREATE TABLE spesies (
    id_spesies INT AUTO_INCREMENT PRIMARY KEY,
    nama_umum VARCHAR(100) NOT NULL,
    nama_ilmiah VARCHAR(100) NOT NULL,
    status_konservasi VARCHAR(50) NOT NULL,
    jenis_pakan_utama VARCHAR(100) NOT NULL
);

-- KS-08: Tabel petugas (termasuk relawan untuk KS-19)
CREATE TABLE petugas (
    id_petugas INT AUTO_INCREMENT PRIMARY KEY,
    nama_petugas VARCHAR(100) NOT NULL,
    peran ENUM('penerima', 'dokter_hewan', 'keeper', 'gudang', 'relawan', 'admin') NOT NULL,
    no_telepon VARCHAR(20)
);

-- KS-02, KS-03, KS-04: Tabel satwa & data penerimaannya
CREATE TABLE satwa (
    id_satwa INT AUTO_INCREMENT PRIMARY KEY,
    kode_satwa VARCHAR(15) UNIQUE,
    nama_satwa VARCHAR(80) NOT NULL,
    id_spesies INT NOT NULL,
    jenis_kelamin ENUM('Jantan', 'Betina') NOT NULL,
    perkiraan_umur INT,
    berat DECIMAL(6,2),
    status_satwa ENUM('karantina', 'rehabilitasi', 'siap_lepas', 'dilepas', 'mati') DEFAULT 'karantina',
    tanggal_masuk DATE NOT NULL,
    asal_satwa ENUM('sitaan', 'serahan_warga', 'korban_konflik') NOT NULL,
    kondisi_awal VARCHAR(200),
    id_petugas_penerima INT NOT NULL,
    FOREIGN KEY (id_spesies) REFERENCES spesies(id_spesies),
    FOREIGN KEY (id_petugas_penerima) REFERENCES petugas(id_petugas)
);

-- KS-05: Tabel kandang
CREATE TABLE kandang (
    id_kandang INT AUTO_INCREMENT PRIMARY KEY,
    kode_kandang VARCHAR(15) UNIQUE NOT NULL,
    tipe_kandang ENUM('karantina', 'rehabilitasi') NOT NULL,
    kapasitas INT NOT NULL,
    lokasi VARCHAR(100) NOT NULL
);

-- KS-05, KS-06, KS-07: Tabel penempatan & riwayat perpindahan kandang
CREATE TABLE penempatan_kandang (
    id_penempatan INT AUTO_INCREMENT PRIMARY KEY,
    id_satwa INT NOT NULL,
    id_kandang INT NOT NULL,
    id_keeper INT NOT NULL,
    tanggal_masuk DATE NOT NULL,
    tanggal_keluar DATE NULL,
    alasan VARCHAR(150),
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_kandang) REFERENCES kandang(id_kandang),
    FOREIGN KEY (id_keeper) REFERENCES petugas(id_petugas)
);

-- KS-12, KS-17: Tabel pemasok
CREATE TABLE pemasok (
    id_pemasok INT AUTO_INCREMENT PRIMARY KEY,
    nama_pemasok VARCHAR(100) NOT NULL,
    telepon VARCHAR(20),
    alamat VARCHAR(150)
);

-- KS-10, KS-17: Tabel obat
CREATE TABLE obat (
    id_obat INT AUTO_INCREMENT PRIMARY KEY,
    id_pemasok INT NOT NULL,
    nama_obat VARCHAR(100) NOT NULL,
    jenis_obat VARCHAR(50),
    satuan VARCHAR(20) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    FOREIGN KEY (id_pemasok) REFERENCES pemasok(id_pemasok)
);

-- KS-09, KS-11: Tabel pemeriksaan medis
CREATE TABLE pemeriksaan_medis (
    id_pemeriksaan INT AUTO_INCREMENT PRIMARY KEY,
    id_satwa INT NOT NULL,
    id_dokter INT NOT NULL,
    tanggal_periksa DATETIME NOT NULL,
    berat DECIMAL(6,2),
    suhu DECIMAL(4,1),
    diagnosis VARCHAR(150) NOT NULL,
    tindakan VARCHAR(200) NOT NULL,
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_dokter) REFERENCES petugas(id_petugas)
);

-- KS-10: Tabel pemberian obat
CREATE TABLE pemberian_obat (
    id_pemberian_obat INT AUTO_INCREMENT PRIMARY KEY,
    id_pemeriksaan INT NOT NULL,
    id_obat INT NOT NULL,
    dosis VARCHAR(50) NOT NULL,
    jumlah INT NOT NULL,
    FOREIGN KEY (id_pemeriksaan) REFERENCES pemeriksaan_medis(id_pemeriksaan),
    FOREIGN KEY (id_obat) REFERENCES obat(id_obat)
);

-- KS-12, KS-16: Tabel pakan
CREATE TABLE pakan (
    id_pakan INT AUTO_INCREMENT PRIMARY KEY,
    id_pemasok INT NOT NULL,
    nama_pakan VARCHAR(100) NOT NULL,
    satuan VARCHAR(20) NOT NULL,
    kalori INT,
    stok DECIMAL(8,2) NOT NULL DEFAULT 0,
    stok_minimum DECIMAL(8,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (id_pemasok) REFERENCES pemasok(id_pemasok)
);

-- KS-13: Tabel jadwal pakan (bisa per spesies atau per satwa)
CREATE TABLE jadwal_pakan (
    id_jadwal INT AUTO_INCREMENT PRIMARY KEY,
    id_spesies INT NULL,
    id_satwa INT NULL,
    id_pakan INT NOT NULL,
    jam TIME NOT NULL,
    takaran DECIMAL(6,2) NOT NULL,
    FOREIGN KEY (id_spesies) REFERENCES spesies(id_spesies),
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_pakan) REFERENCES pakan(id_pakan)
);

-- KS-14, KS-15: Tabel realisasi pemberian pakan harian
CREATE TABLE pemberian_pakan (
    id_pemberian_pakan INT AUTO_INCREMENT PRIMARY KEY,
    id_satwa INT NOT NULL,
    id_pakan INT NOT NULL,
    id_keeper INT NOT NULL,
    tanggal_pakan DATETIME NOT NULL,
    jumlah DECIMAL(6,2) NOT NULL,
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_pakan) REFERENCES pakan(id_pakan),
    FOREIGN KEY (id_keeper) REFERENCES petugas(id_petugas)
);

-- KS-17: Tabel penerimaan pesanan pakan & obat dari pemasok
CREATE TABLE pengadaan_stok (
    id_pengadaan INT AUTO_INCREMENT PRIMARY KEY,
    id_pemasok INT NOT NULL,
    id_petugas INT NOT NULL,
    jenis_barang ENUM('pakan', 'obat') NOT NULL,
    id_pakan INT NULL,
    id_obat INT NULL,
    tanggal_terima DATE NOT NULL,
    jumlah_masuk DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (id_pemasok) REFERENCES pemasok(id_pemasok),
    FOREIGN KEY (id_petugas) REFERENCES petugas(id_petugas),
    FOREIGN KEY (id_pakan) REFERENCES pakan(id_pakan),
    FOREIGN KEY (id_obat) REFERENCES obat(id_obat)
);

-- KS-18: Tabel perilaku & perkembangan harian satwa
CREATE TABLE catatan_perilaku (
    id_catatan INT AUTO_INCREMENT PRIMARY KEY,
    id_satwa INT NOT NULL,
    id_keeper INT NOT NULL,
    tanggal DATE NOT NULL,
    nafsu_makan ENUM('kurang', 'normal', 'baik') NOT NULL,
    aktivitas VARCHAR(100),
    catatan_keeper VARCHAR(200),
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_keeper) REFERENCES petugas(id_petugas)
);

-- KS-19: Tabel jadwal tugas relawan
CREATE TABLE jadwal_relawan (
    id_jadwal_relawan INT AUTO_INCREMENT PRIMARY KEY,
    id_relawan INT NOT NULL,
    id_kandang INT NOT NULL,
    tanggal_tugas DATE NOT NULL,
    keterangan_tugas VARCHAR(150),
    FOREIGN KEY (id_relawan) REFERENCES petugas(id_petugas),
    FOREIGN KEY (id_kandang) REFERENCES kandang(id_kandang)
);

-- KS-20, KS-21: Tabel pelepasliaran satwa
CREATE TABLE pelepasliaran (
    id_pelepasliaran INT AUTO_INCREMENT PRIMARY KEY,
    id_satwa INT UNIQUE NOT NULL,
    id_petugas INT NOT NULL,
    tanggal_lepas DATE NOT NULL,
    lokasi_lepas VARCHAR(150) NOT NULL,
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa),
    FOREIGN KEY (id_petugas) REFERENCES petugas(id_petugas)
);

-- KS-22: Tabel donatur
CREATE TABLE donatur (
    id_donatur INT AUTO_INCREMENT PRIMARY KEY,
    nama_donatur VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    telepon VARCHAR(20)
);

-- KS-22, KS-23: Tabel donasi / adopsi simbolis
CREATE TABLE donasi (
    id_donasi INT AUTO_INCREMENT PRIMARY KEY,
    id_donatur INT NOT NULL,
    id_satwa INT NOT NULL,
    jenis_donasi ENUM('donasi', 'adopsi_simbolis') NOT NULL,
    tanggal_donasi DATE NOT NULL,
    nominal DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (id_donatur) REFERENCES donatur(id_donatur),
    FOREIGN KEY (id_satwa) REFERENCES satwa(id_satwa)
);

-- KS-26: Tabel log audit perubahan status satwa & stok
CREATE TABLE log_audit (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    waktu DATETIME DEFAULT CURRENT_TIMESTAMP,
    jenis_log VARCHAR(50) NOT NULL,
    keterangan VARCHAR(200) NOT NULL
);


-- ============================================================
-- 2. TRIGGER (KS-04, KS-10, KS-14, KS-15, KS-17, KS-26)
-- ============================================================

DELIMITER $$

-- KS-04: Buat kode satwa otomatis (SAT-001, SAT-002, dst.)
CREATE TRIGGER trg_kode_satwa_otomatis
BEFORE INSERT ON satwa
FOR EACH ROW
BEGIN
    DECLARE v_nomor INT;
    IF NEW.kode_satwa IS NULL OR NEW.kode_satwa = '' THEN
        SELECT COALESCE(COUNT(*), 0) + 1 INTO v_nomor FROM satwa;
        SET NEW.kode_satwa = CONCAT('SAT-', LPAD(v_nomor, 3, '0'));
    END IF;
END$$

-- KS-10: Kurangi stok obat saat pemberian obat dicatat
CREATE TRIGGER trg_kurangi_stok_obat
BEFORE INSERT ON pemberian_obat
FOR EACH ROW
BEGIN
    DECLARE v_stok INT;
    SELECT stok INTO v_stok FROM obat WHERE id_obat = NEW.id_obat;
    IF v_stok < NEW.jumlah THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stok obat tidak mencukupi!';
    END IF;
    UPDATE obat SET stok = stok - NEW.jumlah WHERE id_obat = NEW.id_obat;
END$$

-- KS-14 & KS-15: Tolak jika stok kurang, dan kurangi stok pakan otomatis
CREATE TRIGGER trg_kurangi_stok_pakan
BEFORE INSERT ON pemberian_pakan
FOR EACH ROW
BEGIN
    DECLARE v_stok DECIMAL(8,2);
    SELECT stok INTO v_stok FROM pakan WHERE id_pakan = NEW.id_pakan;
    IF v_stok < NEW.jumlah THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stok pakan tidak mencukupi!';
    END IF;
    UPDATE pakan SET stok = stok - NEW.jumlah WHERE id_pakan = NEW.id_pakan;
END$$

-- KS-17: Tambah stok pakan atau obat otomatis saat pengadaan diterima
CREATE TRIGGER trg_tambah_stok_pengadaan
AFTER INSERT ON pengadaan_stok
FOR EACH ROW
BEGIN
    IF NEW.jenis_barang = 'pakan' THEN
        UPDATE pakan SET stok = stok + NEW.jumlah_masuk WHERE id_pakan = NEW.id_pakan;
    ELSEIF NEW.jenis_barang = 'obat' THEN
        UPDATE obat SET stok = stok + NEW.jumlah_masuk WHERE id_obat = NEW.id_obat;
    END IF;
END$$

-- KS-26: Log perubahan status satwa
CREATE TRIGGER trg_log_status_satwa
AFTER UPDATE ON satwa
FOR EACH ROW
BEGIN
    IF OLD.status_satwa <> NEW.status_satwa THEN
        INSERT INTO log_audit (jenis_log, keterangan)
        VALUES ('STATUS_SATWA', CONCAT(NEW.nama_satwa, ': ', OLD.status_satwa, ' -> ', NEW.status_satwa));
    END IF;
END$$

-- KS-26: Log perubahan stok pakan
CREATE TRIGGER trg_log_stok_pakan
AFTER UPDATE ON pakan
FOR EACH ROW
BEGIN
    IF OLD.stok <> NEW.stok THEN
        INSERT INTO log_audit (jenis_log, keterangan)
        VALUES ('STOK_PAKAN', CONCAT(NEW.nama_pakan, ': ', OLD.stok, ' -> ', NEW.stok));
    END IF;
END$$

-- KS-26: Log perubahan stok obat
CREATE TRIGGER trg_log_stok_obat
AFTER UPDATE ON obat
FOR EACH ROW
BEGIN
    IF OLD.stok <> NEW.stok THEN
        INSERT INTO log_audit (jenis_log, keterangan)
        VALUES ('STOK_OBAT', CONCAT(NEW.nama_obat, ': ', OLD.stok, ' -> ', NEW.stok));
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- 3. VIEW (KS-11, KS-16, KS-24, KS-25)
-- ============================================================

-- KS-11: Riwayat medis satwa dari terbaru ke terlama
CREATE VIEW v_riwayat_medis AS
SELECT
    s.kode_satwa,
    s.nama_satwa,
    pm.tanggal_periksa,
    p.nama_petugas AS dokter,
    pm.berat,
    pm.suhu,
    pm.diagnosis,
    pm.tindakan
FROM pemeriksaan_medis pm
JOIN satwa s ON pm.id_satwa = s.id_satwa
JOIN petugas p ON pm.id_dokter = p.id_petugas
ORDER BY pm.tanggal_periksa DESC;

-- KS-16: Peringatan pakan yang stoknya di bawah batas minimum
CREATE VIEW v_peringatan_stok_pakan AS
SELECT
    pk.nama_pakan,
    pk.stok,
    pk.stok_minimum,
    pk.satuan,
    pm.nama_pemasok,
    pm.telepon
FROM pakan pk
JOIN pemasok pm ON pk.id_pemasok = pm.id_pemasok
WHERE pk.stok < pk.stok_minimum;

-- KS-24: Laporan jumlah satwa per status dan per spesies
CREATE VIEW v_jumlah_satwa AS
SELECT
    sp.nama_umum AS spesies,
    s.status_satwa,
    COUNT(s.id_satwa) AS jumlah_satwa
FROM spesies sp
LEFT JOIN satwa s ON sp.id_spesies = s.id_spesies
GROUP BY sp.nama_umum, s.status_satwa;

-- KS-25: Laporan angka kesembuhan dan pelepasliaran per spesies per periode
CREATE VIEW v_kesembuhan_spesies AS
SELECT
    DATE_FORMAT(s.tanggal_masuk, '%Y-%m') AS periode,
    sp.nama_umum AS spesies,
    COUNT(s.id_satwa) AS total_masuk,
    SUM(CASE WHEN s.status_satwa IN ('siap_lepas', 'dilepas') THEN 1 ELSE 0 END) AS jumlah_sembuh,
    SUM(CASE WHEN s.status_satwa = 'dilepas' THEN 1 ELSE 0 END) AS jumlah_dilepas
FROM satwa s
JOIN spesies sp ON s.id_spesies = sp.id_spesies
GROUP BY DATE_FORMAT(s.tanggal_masuk, '%Y-%m'), sp.nama_umum;


-- ============================================================
-- 4. FUNCTION, PROCEDURE, KONDISIONAL, LOOPING, & TRANSACTION
-- ============================================================

DELIMITER $$

-- KS-23: Function menghitung total donasi per satwa
CREATE FUNCTION fn_total_donasi_satwa(p_id_satwa INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SELECT COALESCE(SUM(nominal), 0) INTO v_total
    FROM donasi
    WHERE id_satwa = p_id_satwa;
    RETURN v_total;
END$$

-- KS-23: Function menghitung total donasi per donatur
CREATE FUNCTION fn_total_donasi_donatur(p_id_donatur INT)
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SELECT COALESCE(SUM(nominal), 0) INTO v_total
    FROM donasi
    WHERE id_donatur = p_id_donatur;
    RETURN v_total;
END$$

-- KS-06 & KS-07: Procedure penempatan/pindah kandang dengan kondisional IF kapasitas
CREATE PROCEDURE sp_pindah_kandang(
    IN p_id_satwa INT,
    IN p_id_kandang_baru INT,
    IN p_id_keeper INT,
    IN p_alasan VARCHAR(150)
)
BEGIN
    DECLARE v_kapasitas INT;
    DECLARE v_terisi INT;

    SELECT kapasitas INTO v_kapasitas FROM kandang WHERE id_kandang = p_id_kandang_baru;
    SELECT COUNT(*) INTO v_terisi
    FROM penempatan_kandang
    WHERE id_kandang = p_id_kandang_baru AND tanggal_keluar IS NULL;

    IF v_terisi >= v_kapasitas THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kandang tujuan sudah penuh!';
    ELSE
        UPDATE penempatan_kandang
        SET tanggal_keluar = CURDATE()
        WHERE id_satwa = p_id_satwa AND tanggal_keluar IS NULL;

        INSERT INTO penempatan_kandang (id_satwa, id_kandang, id_keeper, tanggal_masuk, alasan)
        VALUES (p_id_satwa, p_id_kandang_baru, p_id_keeper, CURDATE(), p_alasan);
    END IF;
END$$

-- KS-15 & Poin 8: Contoh Looping (WHILE) + Kondisional (IF) untuk cek status stok seluruh pakan
CREATE PROCEDURE sp_cek_semua_pakan_loop()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_max INT;
    DECLARE v_nama VARCHAR(100);
    DECLARE v_stok DECIMAL(8,2);
    DECLARE v_min DECIMAL(8,2);
    DECLARE v_hasil VARCHAR(500) DEFAULT '';

    SELECT MAX(id_pakan) INTO v_max FROM pakan;

    WHILE i <= v_max DO
        SELECT nama_pakan, stok, stok_minimum
        INTO v_nama, v_stok, v_min
        FROM pakan WHERE id_pakan = i;

        IF v_stok < v_min THEN
            SET v_hasil = CONCAT(v_hasil, '[MENIPIS: ', v_nama, ' sisa ', v_stok, '] ');
        ELSE
            SET v_hasil = CONCAT(v_hasil, '[AMAN: ', v_nama, '] ');
        END IF;

        SET i = i + 1;
    END WHILE;

    SELECT v_hasil AS ringkasan_cek_stok_loop;
END$$

-- KS-20 & KS-21: Procedure pelepasliaran dengan TRANSACTION
CREATE PROCEDURE sp_lepas_satwa(
    IN p_id_satwa INT,
    IN p_id_petugas INT,
    IN p_lokasi VARCHAR(150)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    START TRANSACTION;

    SELECT status_satwa INTO v_status FROM satwa WHERE id_satwa = p_id_satwa;

    IF v_status <> 'siap_lepas' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gagal: Satwa belum berstatus siap_lepas!';
    ELSE
        INSERT INTO pelepasliaran (id_satwa, id_petugas, tanggal_lepas, lokasi_lepas)
        VALUES (p_id_satwa, p_id_petugas, CURDATE(), p_lokasi);

        UPDATE satwa SET status_satwa = 'dilepas' WHERE id_satwa = p_id_satwa;

        UPDATE penempatan_kandang
        SET tanggal_keluar = CURDATE()
        WHERE id_satwa = p_id_satwa AND tanggal_keluar IS NULL;

        COMMIT;
    END IF;
END$$

DELIMITER ;


-- ============================================================
-- 5. INSERT DATA CONTOH (DML)
-- ============================================================

INSERT INTO spesies (nama_umum, nama_ilmiah, status_konservasi, jenis_pakan_utama) VALUES
('Orangutan Kalimantan', 'Pongo pygmaeus', 'Critically Endangered', 'Buah-buahan'),
('Rangkong Badak', 'Buceros rhinoceros', 'Vulnerable', 'Buah ara dan serangga'),
('Penyu Hijau', 'Chelonia mydas', 'Endangered', 'Rumput laut dan ikan kecil'),
('Kukang Jawa', 'Nycticebus javanicus', 'Critically Endangered', 'Pisang dan jangkrik');

INSERT INTO petugas (nama_petugas, peran, no_telepon) VALUES
('Rina', 'admin', '081211110001'),
('Dedi', 'penerima', '081211110002'),
('drh. Sinta', 'dokter_hewan', '081211110003'),
('Agus', 'keeper', '081211110004'),
('Bambang', 'gudang', '081211110005'),
('Nadia', 'relawan', '081211110006');

-- kode_satwa dikosongkan agar dibuat otomatis oleh Trigger KS-04
INSERT INTO satwa (nama_satwa, id_spesies, jenis_kelamin, perkiraan_umur, berat, status_satwa, tanggal_masuk, asal_satwa, kondisi_awal, id_petugas_penerima) VALUES
('Bara', 1, 'Jantan', 4, 26.50, 'karantina', '2026-10-03', 'sitaan', 'Dehidrasi ringan dan luka lecet', 2),
('Lestari', 1, 'Betina', 6, 33.00, 'siap_lepas', '2026-10-05', 'korban_konflik', 'Sehat setelah pemulihan', 2),
('Gading', 2, 'Jantan', 3, 2.40, 'rehabilitasi', '2026-10-20', 'sitaan', 'Bulu sayap kanan patah', 2),
('Samudra', 3, 'Betina', 7, 41.50, 'rehabilitasi', '2026-11-02', 'serahan_warga', 'Luka jaring di sirip', 2),
('Malam', 4, 'Jantan', 2, 0.90, 'karantina', '2026-11-08', 'sitaan', 'Infeksi gusi', 2);

INSERT INTO kandang (kode_kandang, tipe_kandang, kapasitas, lokasi) VALUES
('K-KAR-01', 'karantina', 2, 'Blok A Karantina'),
('K-REH-01', 'rehabilitasi', 3, 'Blok B Primata'),
('K-REH-02', 'rehabilitasi', 3, 'Blok C Burung & Kolam');

INSERT INTO penempatan_kandang (id_satwa, id_kandang, id_keeper, tanggal_masuk, tanggal_keluar, alasan) VALUES
(1, 1, 4, '2026-10-03', NULL, 'Karantina awal masuk'),
(5, 1, 4, '2026-11-08', NULL, 'Karantina pengobatan gusi'),
(2, 2, 4, '2026-10-20', NULL, 'Persiapan lepas liar'),
(3, 3, 4, '2026-10-25', NULL, 'Rehabilitasi terbang'),
(4, 3, 4, '2026-11-03', NULL, 'Rehabilitasi kolam');

INSERT INTO pemasok (nama_pemasok, telepon, alamat) VALUES
('CV Agro Segar', '0228765432', 'Lembang, Bandung Barat'),
('PT Vet Farma', '0217654321', 'Cikarang, Bekasi');

INSERT INTO obat (id_pemasok, nama_obat, jenis_obat, satuan, stok) VALUES
(2, 'Amoxicillin Vet', 'Antibiotik', 'ml', 100),
(2, 'Vitamin B-Complex', 'Vitamin', 'ml', 120),
(2, 'Salep Gentamicin', 'Obat Luar', 'tube', 20);

INSERT INTO pakan (id_pemasok, nama_pakan, satuan, kalori, stok, stok_minimum) VALUES
(1, 'Pisang Kepok', 'kg', 890, 30.00, 15.00),
(1, 'Buah Ara', 'kg', 740, 5.00, 10.00),
(1, 'Rumput Laut & Ikan', 'kg', 650, 20.00, 10.00),
(1, 'Jangkrik', 'ons', 120, 3.00, 5.00);

INSERT INTO pemeriksaan_medis (id_satwa, id_dokter, tanggal_periksa, berat, suhu, diagnosis, tindakan) VALUES
(1, 3, '2026-10-04 09:00:00', 26.00, 38.2, 'Dehidrasi & lecet', 'Pemberian salep dan vitamin'),
(1, 3, '2026-10-18 10:00:00', 26.50, 37.5, 'Kondisi membaik', 'Suntik vitamin lanjutan'),
(5, 3, '2026-11-09 11:00:00', 0.90, 37.0, 'Infeksi gusi', 'Pemberian antibiotik');

INSERT INTO pemberian_obat (id_pemeriksaan, id_obat, dosis, jumlah) VALUES
(1, 3, '2x sehari', 1),
(1, 2, '1x3 ml', 3),
(2, 2, '1x3 ml', 3),
(3, 1, '2x2 ml', 10);

INSERT INTO jadwal_pakan (id_spesies, id_satwa, id_pakan, jam, takaran) VALUES
(1, NULL, 1, '08:00:00', 2.50),
(2, NULL, 2, '08:00:00', 0.80),
(3, NULL, 3, '09:00:00', 2.00),
(NULL, 5, 4, '19:00:00', 0.50);

INSERT INTO pemberian_pakan (id_satwa, id_pakan, id_keeper, tanggal_pakan, jumlah) VALUES
(1, 1, 4, '2026-12-01 08:00:00', 2.50),
(2, 1, 4, '2026-12-01 08:05:00', 2.50),
(3, 2, 4, '2026-12-01 08:10:00', 0.80),
(4, 3, 4, '2026-12-01 09:00:00', 2.00);

INSERT INTO pengadaan_stok (id_pemasok, id_petugas, jenis_barang, id_pakan, id_obat, tanggal_terima, jumlah_masuk) VALUES
(1, 5, 'pakan', 1, NULL, '2026-12-03', 15.00),
(2, 5, 'obat', NULL, 1, '2026-12-03', 30);

INSERT INTO catatan_perilaku (id_satwa, id_keeper, tanggal, nafsu_makan, aktivitas, catatan_keeper) VALUES
(1, 4, '2026-12-01', 'baik', 'Mulai aktif memanjat', 'Luka sudah kering'),
(2, 4, '2026-12-01', 'baik', 'Mandiri membuat sarang', 'Siap dilepasliarkan');

INSERT INTO jadwal_relawan (id_relawan, id_kandang, tanggal_tugas, keterangan_tugas) VALUES
(6, 2, '2026-12-10', 'Membersihkan kandang primata'),
(6, 3, '2026-12-11', 'Menyiapkan pakan burung dan kolam');

INSERT INTO donatur (nama_donatur, email, telepon) VALUES
('Budi Santoso', 'budi@gmail.com', '0811223344'),
('PT Hijau Lestari', 'csr@hijaulestari.co.id', '0215558899'),
('Citra Kirana', 'citra@gmail.com', '0813998877');

INSERT INTO donasi (id_donatur, id_satwa, jenis_donasi, tanggal_donasi, nominal) VALUES
(1, 1, 'adopsi_simbolis', '2026-10-15', 1500000),
(2, 2, 'adopsi_simbolis', '2026-10-25', 5000000),
(3, 4, 'donasi', '2026-11-12', 1000000),
(1, 3, 'donasi', '2026-12-01', 750000);


-- ============================================================
-- 6. PENGUJIAN FITUR (QUERY, SUBQUERY, VIEW, LOOP, TRANSACTION)
-- ============================================================

-- Uji pindah kandang Bara (id_satwa=1) dari karantina ke rehabilitasi (KS-07)
UPDATE satwa SET status_satwa = 'rehabilitasi' WHERE id_satwa = 1;
CALL sp_pindah_kandang(1, 2, 4, 'Selesai masa karantina');

-- Uji pelepasliaran Lestari (id_satwa=2, status siap_lepas) dengan Transaction (KS-20 & KS-21)
CALL sp_lepas_satwa(2, 1, 'Taman Nasional Sebangau');

-- Uji Looping pengecekan stok seluruh pakan
CALL sp_cek_semua_pakan_loop();

-- Uji View (KS-11, KS-16, KS-24, KS-25)
SELECT * FROM v_riwayat_medis WHERE kode_satwa = 'SAT-001';
SELECT * FROM v_peringatan_stok_pakan;
SELECT * FROM v_jumlah_satwa;
SELECT * FROM v_kesembuhan_spesies;

-- Uji Stored Function Total Donasi (KS-23)
SELECT kode_satwa, nama_satwa, fn_total_donasi_satwa(id_satwa) AS total_donasi
FROM satwa;

SELECT nama_donatur, fn_total_donasi_donatur(id_donatur) AS total_donasi
FROM donatur;

-- Uji SQL Functions, Subquery, & Ranking (Poin 8)
-- Menampilkan donasi yang nominalnya di atas rata-rata beserta ranking-nya
SELECT
    d.nama_donatur,
    s.nama_satwa,
    dn.nominal,
    DENSE_RANK() OVER (ORDER BY dn.nominal DESC) AS peringkat_donasi
FROM donasi dn
JOIN donatur d ON dn.id_donatur = d.id_donatur
JOIN satwa s ON dn.id_satwa = s.id_satwa
WHERE dn.nominal > (SELECT AVG(nominal) FROM donasi);

-- Contoh Transaction manual dengan ROLLBACK (Poin 8)
START TRANSACTION;
UPDATE pakan SET stok = stok + 50 WHERE id_pakan = 2;
ROLLBACK;

-- Uji Log Audit (KS-26)
SELECT * FROM log_audit;
