# dal/taraftarlar_dal.py
from db import get_db_connection

def taraftar_kaydet_dal(ad, soyad, tc_no, telefon, sifre_hash):
    conn = get_db_connection()
    cursor = conn.cursor()
    sonuc = ""
    try:
        # TaraftarKayit prosedürü 5 IN, 1 OUT parametresi alır
        args = (ad, soyad, tc_no, telefon, sifre_hash, '')
        result_args = cursor.callproc('TaraftarKayit', args)
        conn.commit()
        # OUT parametresini (6. parametre, indeksi 5) alıyoruz
        sonuc = result_args[5]
    except Exception as e:
        sonuc = f"HATA: {str(e)}"
    finally:
        cursor.close()
        conn.close()
    return sonuc

def taraftar_giris_dal(tc_no):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    taraftar = None
    try:
        # TaraftarGiris prosedürünü çağırıyoruz
        cursor.callproc('TaraftarGiris', (tc_no,))
        for result in cursor.stored_results():
            taraftar = result.fetchone()
    except Exception as e:
        print(f"HATA: {e}")
    finally:
        cursor.close()
        conn.close()
    return taraftar