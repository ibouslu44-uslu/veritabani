from db import get_db_connection

def maclari_getir_dal():
    """Veritabanındaki tüm maçları GetMaclar prosedürü ile çeker."""
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True) # Verileri sözlük yapısında almak için
    maclar = []
    try:
        # Daha önce oluşturduğumuz prosedürü çağırıyoruz
        cursor.callproc('GetMaclar')
        for result in cursor.stored_results():
            maclar = result.fetchall()
    except Exception as e:
        print(f"DAL Hatası (Maç Listeleme): {e}")
    finally:
        cursor.close()
        conn.close()
    return maclar

def bilet_satin_al_dal(mac_id, taraftar_id, koltuk_no, fiyat):
    """BiletSatin prosedürünü tetikler."""
    conn = get_db_connection()
    cursor = conn.cursor()
    sonuc = ""
    try:
        # Prosedür parametreleri: mac_id, taraftar_id, koltuk_no, fiyat, OUT p_sonuc
        args = (mac_id, taraftar_id, koltuk_no, fiyat, '')
        result_args = cursor.callproc('BiletSatin', args)
        conn.commit()
        # OUT parametresi olan p_Sonuc'u (index 4) döndürür
        sonuc = result_args[4]
    except Exception as e:
        sonuc = f"HATA: DAL seviyesinde hata oluştu - {str(e)}"
    finally:
        cursor.close()
        conn.close()
    return sonuc