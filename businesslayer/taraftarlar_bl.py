from dal.taraftarlar_dal import taraftar_kaydet_dal, taraftar_giris_dal
# Werkzeug kütüphanesine artık ihtiyacımız yok, silebilirsin veya kalabilir.

def taraftar_kaydi_yap_bl(ad, soyad, tc_no, telefon, sifre):
    if len(tc_no) != 11 or not tc_no.isdigit():
        return "HATA: TC Kimlik numarası 11 haneli rakamlardan oluşmalıdır."
    if len(sifre) < 6:
        return "HATA: Şifre en az 6 karakter olmalıdır."

    # ŞİFRELEMEYİ KALDIRDIK: Artık hash oluşturmuyoruz, direkt sifre gönderiyoruz.
    return taraftar_kaydet_dal(ad, soyad, tc_no, telefon, sifre)

def taraftar_giris_yap_bl(tc_no, sifre):
    taraftar = taraftar_giris_dal(tc_no)
    if taraftar:
        # Sütun isimlerini veritabanındakiyle aynı (case-sensitive) kullanın
        db_sifre = taraftar.get('sifre') or taraftar.get('Sifre')
        
        if db_sifre == sifre:
            return {
                "durum": True, 
                "mesaj": "Giriş başarılı.", 
                "taraftar_id": taraftar.get('Taraftar_ID') or taraftar.get('taraftar_id'),
                "ad": taraftar.get('Ad') or taraftar.get('ad') # Burası önemli!
            }
        else:
            return {"durum": False, "mesaj": "Hatalı şifre girdiniz."}
    return {"durum": False, "mesaj": "Kullanıcı bulunamadı."}