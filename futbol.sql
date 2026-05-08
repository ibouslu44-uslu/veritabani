-- ================================================
-- VERİTABANI: futbol
-- Düzeltilmiş ve temizlenmiş versiyon
-- ================================================

CREATE DATABASE IF NOT EXISTS mac_bilet;
USE mac_bilet;

-- ================================================
-- TABLO: Stadyumlar
-- ================================================
CREATE TABLE Stadyumlar (
    Stad_ID  INT          PRIMARY KEY AUTO_INCREMENT,
    Stad_Adi VARCHAR(100) NOT NULL,
    Kapasite INT          NOT NULL,
    Sehir    VARCHAR(50)  NOT NULL
);

-- ================================================
-- TABLO: Maclar
-- ================================================
CREATE TABLE Maclar (
    Mac_ID       INT          PRIMARY KEY AUTO_INCREMENT,
    Ev_Sahibi    VARCHAR(100) NOT NULL,
    Rakip_Takim  VARCHAR(100) NOT NULL,
    Tarih        DATE         NOT NULL,
    Saat         TIME         NOT NULL,
    Stad_ID      INT          NOT NULL,
    FOREIGN KEY (Stad_ID) REFERENCES Stadyumlar(Stad_ID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ================================================
-- TABLO: Taraftarlar
-- ================================================
CREATE TABLE Taraftarlar (
    Taraftar_ID INT          PRIMARY KEY AUTO_INCREMENT,
    Ad          VARCHAR(50)  NOT NULL,
    Soyad       VARCHAR(50)  NOT NULL,
    TC_No       CHAR(11)     NOT NULL UNIQUE,
    Telefon     VARCHAR(15),
    Sifre       VARCHAR(255) NOT NULL   -- Uygulama tarafında bcrypt ile hash'lenmiş değer saklanmalı
);

-- ================================================
-- TABLO: Biletler
-- ================================================
CREATE TABLE Biletler (
    Bilet_ID    INT           PRIMARY KEY AUTO_INCREMENT,
    Koltuk_No   VARCHAR(10)   NOT NULL,
    Fiyat       DECIMAL(10,2) NOT NULL,
    Mac_ID      INT           NOT NULL,
    Taraftar_ID INT           NOT NULL,
    FOREIGN KEY (Mac_ID) REFERENCES Maclar(Mac_ID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (Taraftar_ID) REFERENCES Taraftarlar(Taraftar_ID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    UNIQUE (Mac_ID, Koltuk_No)
);

-- ================================================
-- TABLO: BiletLog (trigger için log tablosu)
-- ================================================
CREATE TABLE IF NOT EXISTS BiletLog (
    Log_ID    INT         PRIMARY KEY AUTO_INCREMENT,
    Bilet_ID  INT,
    Mac_ID    INT,
    Koltuk_No VARCHAR(10),
    Islem     VARCHAR(20),
    Tarih     DATETIME    DEFAULT NOW()
);

-- ================================================
-- DELIMITER bloğu başlıyor
-- ================================================
DELIMITER $$

-- ================================================
-- PROCEDURE: Bilet Satın Alma
-- ================================================
CREATE PROCEDURE BiletSatin(
    IN  p_Mac_ID      INT,
    IN  p_Taraftar_ID INT,
    IN  p_Koltuk_No   VARCHAR(10),
    IN  p_Fiyat       DECIMAL(10,2),
    OUT p_Sonuc       VARCHAR(100)
)
BEGIN
    DECLARE v_kapasite   INT;
    DECLARE v_bilet_sayi INT;
    DECLARE v_koltuk_var INT;

    -- Stadyum kapasitesini al
    SELECT s.Kapasite INTO v_kapasite
    FROM Maclar m
    JOIN Stadyumlar s ON m.Stad_ID = s.Stad_ID
    WHERE m.Mac_ID = p_Mac_ID;

    -- Mevcut bilet sayısını al
    SELECT COUNT(*) INTO v_bilet_sayi
    FROM Biletler
    WHERE Mac_ID = p_Mac_ID;

    -- Koltuk dolu mu?
    SELECT COUNT(*) INTO v_koltuk_var
    FROM Biletler
    WHERE Mac_ID = p_Mac_ID AND Koltuk_No = p_Koltuk_No;

    IF v_koltuk_var > 0 THEN
        SET p_Sonuc = 'HATA: Bu koltuk zaten dolu.';
    ELSEIF v_bilet_sayi >= v_kapasite THEN
        SET p_Sonuc = 'HATA: Stadyum kapasitesi doldu.';
    ELSE
        INSERT INTO Biletler (Koltuk_No, Fiyat, Mac_ID, Taraftar_ID)
        VALUES (p_Koltuk_No, p_Fiyat, p_Mac_ID, p_Taraftar_ID);
        SET p_Sonuc = 'BASARILI: Bilet satin alindi.';
    END IF;
END$$

-- ================================================
-- PROCEDURE: Taraftar Kaydı
-- ================================================
CREATE PROCEDURE TaraftarKayit(
    IN  p_Ad      VARCHAR(50),
    IN  p_Soyad   VARCHAR(50),
    IN  p_TC_No   CHAR(11),
    IN  p_Telefon VARCHAR(15),
    IN  p_Sifre   VARCHAR(255),
    OUT p_Sonuc   VARCHAR(100)
)
BEGIN
    DECLARE v_tc_var INT;

    SELECT COUNT(*) INTO v_tc_var
    FROM Taraftarlar
    WHERE TC_No = p_TC_No;

    IF v_tc_var > 0 THEN
        SET p_Sonuc = 'HATA: Bu TC numarasi zaten kayitli.';
    ELSE
        INSERT INTO Taraftarlar (Ad, Soyad, TC_No, Telefon, Sifre)
        VALUES (p_Ad, p_Soyad, p_TC_No, p_Telefon, p_Sifre);
        SET p_Sonuc = 'BASARILI: Taraftar kaydedildi.';
    END IF;
END$$

-- ================================================
-- TRIGGER: Bilet Silinince Log
-- ================================================
CREATE TRIGGER trg_BiletSilindi
AFTER DELETE ON Biletler
FOR EACH ROW
BEGIN
    INSERT INTO BiletLog (Bilet_ID, Mac_ID, Koltuk_No, Islem)
    VALUES (OLD.Bilet_ID, OLD.Mac_ID, OLD.Koltuk_No, 'SILINDI');
END$$

-- ================================================
-- TRIGGER: Kapasite Dolunca Bilet Engelleme
-- ================================================
CREATE TRIGGER trg_KapasiteKontrol
BEFORE INSERT ON Biletler
FOR EACH ROW
BEGIN
    DECLARE v_kapasite   INT;
    DECLARE v_bilet_sayi INT;

    SELECT s.Kapasite INTO v_kapasite
    FROM Maclar m
    JOIN Stadyumlar s ON m.Stad_ID = s.Stad_ID
    WHERE m.Mac_ID = NEW.Mac_ID;

    SELECT COUNT(*) INTO v_bilet_sayi
    FROM Biletler
    WHERE Mac_ID = NEW.Mac_ID;

    IF v_bilet_sayi >= v_kapasite THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stadyum kapasitesi doldu, bilet eklenemez.';
    END IF;
END$$

-- ================================================
-- FUNCTION: Maçın Bilet Sayısını Döndür
-- ================================================
CREATE FUNCTION MacBiletSayisi(p_Mac_ID INT)
RETURNS INT
READS SQL DATA
-- NOT: Veri değişebildiğinden DETERMINISTIC kaldırıldı
BEGIN
    DECLARE v_sayi INT;
    SELECT COUNT(*) INTO v_sayi
    FROM Biletler
    WHERE Mac_ID = p_Mac_ID;
    RETURN v_sayi;
END$$

-- ================================================
-- FUNCTION: Taraftarın Toplam Harcaması
-- ================================================
CREATE FUNCTION TaraftarHarcama(p_Taraftar_ID INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
-- NOT: Veri değişebildiğinden DETERMINISTIC kaldırıldı
BEGIN
    DECLARE v_toplam DECIMAL(10,2);
    SELECT COALESCE(SUM(Fiyat), 0) INTO v_toplam
    FROM Biletler
    WHERE Taraftar_ID = p_Taraftar_ID;
    RETURN v_toplam;
END$$

DELIMITER ;


DELIMITER $$
CREATE PROCEDURE TaraftarGiris(IN p_TC_No CHAR(11))
BEGIN
    SELECT Taraftar_ID, Ad, Soyad, Sifre FROM Taraftarlar WHERE TC_No = p_TC_No;
END$$
DELIMITER ;

use mac_bilet;

insert into taraftarlar (Ad,Soyad,TC_No,Telefon,Sifre) values('YUSUF','Karapınar',12345678946,05789874544,'$2a$12$bFnh4yIqKG7stPLIkgDJ9O.ghSGhrS7/XJ5nXxkCZvoUJwBmrKTpi');
select * from mac_bilet.taraftarlar;

SHOW PROCEDURE STATUS WHERE Db = 'mac_bilet';

DELIMITER //

CREATE PROCEDURE mac_bilet.TaraftarGiris(
    IN p_kullanici_adi VARCHAR(50)
)
BEGIN
    -- Kullanıcı adına göre şifre (hash) bilgisini getirir
    -- Flask tarafında bcrypt.check_password_hash ile kontrol edeceksin
    SELECT sifre FROM taraftarlar WHERE kullaniciadi = p_kullanici_adi;
END //

DELIMITER ;