-- 1. Buat Skema SALAM
CREATE SCHEMA SALAM; 

-- [2] SOAL 3: DEFINISI TABEL mahasiswas
-------------------------------------------------------------------------
-- 2. Buat Tabel mahasiswas (dengan PK, UNIQUE, CHECK, dan Pembeda)
CREATE TABLE SALAM.mahasiswas (
	id SERIAL PRIMARY KEY,
	nim VARCHAR(10) NOT NULL UNIQUE,
	nama_lengkap VARCHAR(100) NOT NULL,
	activity_type VARCHAR(50) NOT NULL,
	-- Check Constraint
	status_code INTEGER NOT NULL CHECK (status_code IN (1, 2, 3)),
	-- Kolom Pembeda Unik
	audit_signature VARCHAR(50) DEFAULT 'INITIAL_DAPA_095_MHS' NOT NULL
);

-- 3. Insert Data Uji Awal yang VALID
INSERT INTO SALAM.mahasiswas (nim, nama_lengkap, activity_type, status_code) 
VALUES ('2022095', 'Dapa Uji', 'AJUAN_CUTI', 1);


-- [3] SOAL 4: DEFINISI ROLE DAN HAK AKSES
-------------------------------------------------------------------------

-- A. ROLE: backend_dev (CRUD)
CREATE ROLE backend_dev LOGIN PASSWORD 'dev_secure_dapa';
GRANT CONNECT ON DATABASE salam_dapa TO backend_dev;
GRANT USAGE ON SCHEMA SALAM TO backend_dev;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA SALAM TO backend_dev;

-- B. ROLE: bi_dev (READ ONLY)
CREATE ROLE bi_dev LOGIN PASSWORD 'bi_secure_dapa';
GRANT CONNECT ON DATABASE salam_dapa TO bi_dev;
GRANT USAGE ON SCHEMA SALAM TO bi_dev;
GRANT SELECT ON ALL TABLES IN SCHEMA SALAM TO bi_dev;

-- C. ROLE: data_engineer (ALL PRIVILEGES)
CREATE ROLE data_engineer LOGIN PASSWORD 'de_secure_dapa';
GRANT CONNECT ON DATABASE salam_dapa TO data_engineer;
GRANT ALL PRIVILEGES ON SCHEMA SALAM TO data_engineer;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA SALAM TO data_engineer;
ALTER ROLE data_engineer CREATEDB CREATEROLE; 


-- [4] PERBAIKAN HAK AKSES (USAGE SEQUENCE & KEPEMILIKAN)
-------------------------------------------------------------------------
-- Wajib untuk mengatasi ERROR: permission denied for sequence/owner

-- 1. Berikan Hak USAGE pada SEQUENCE (diperlukan untuk kolom SERIAL pada INSERT)
GRANT USAGE ON SEQUENCE SALAM.mahasiswas_id_seq TO backend_dev;
GRANT USAGE ON SEQUENCE SALAM.mahasiswas_id_seq TO data_engineer;

-- 2. Ubah Kepemilikan Tabel ke data_engineer (agar ia bisa DROP objek)
ALTER TABLE SALAM.mahasiswas OWNER TO data_engineer;

-- 3. Tetapkan Default Privileges untuk Tabel & Sequence yang AKAN DIBUAT
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA SALAM
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO backend_dev;
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA SALAM
GRANT USAGE ON SEQUENCES TO backend_dev;

ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA SALAM
GRANT SELECT ON TABLES TO bi_dev;

ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA SALAM
GRANT ALL ON TABLES TO data_engineer;
ALTER DEFAULT PRIVILEGES FOR USER postgres IN SCHEMA SALAM
GRANT ALL ON SEQUENCES TO data_engineer;