from dal.maclar_dal import maclari_getir_dal, bilet_satin_al_dal

def aktif_maclari_listele_bl():
    """
    DAL'dan gelen maç listesini alır. 
    Gerekirse burada tarih filtrelemesi gibi ekstra mantıklar eklenebilir.
    """
    return maclari_getir_dal()

def bilet_al_bl(mac_id, taraftar_id, koltuk_no, fiyat):
    """
    Bilet alma işlemi öncesi iş kurallarını kontrol eder.
    """
    # Koltuk numarası format kontrolü (Örn: Boş olmamalı)
    if not koltuk_no or len(koltuk_no.strip()) == 0:
        return "HATA: Lütfen geçerli bir koltuk numarası girin."

    # Fiyat kontrolü
    if float(fiyat) <= 0:
        return "HATA: Geçersiz fiyat bilgisi."

    # Her şey tamamsa DAL'a gönder
    return bilet_satin_al_dal(mac_id, taraftar_id, koltuk_no, fiyat)