from flask import Blueprint, render_template, request, redirect, url_for, flash, session
from businesslayer.maclar_bl import aktif_maclari_listele_bl, bilet_al_bl

maclar_bp = Blueprint('maclar', __name__)

@maclar_bp.route('/maclar')
def mac_listesi():
    if 'taraftar_id' not in session:
        return redirect(url_for('taraftar.login'))

    maclar = aktif_maclari_listele_bl()
    
    # EKLENEN KISIM: Gelen veriyi terminale yazdır
    print("VERİTABANINDAN GELEN MAÇLAR:", maclar) 
    
    kullanici_ad = session.get('ad', 'Taraftar')
    return render_template('maclar.html', maclar=maclar, ad=kullanici_ad)

@maclar_bp.route('/bilet-al', methods=['POST'])
def bilet_al():
    if 'taraftar_id' not in session:
        return redirect(url_for('taraftar.login'))

    mac_id = request.form['mac_id']
    taraftar_id = session['taraftar_id'] # Giriş yapan kullanıcının gerçek ID'si!
    koltuk_no = request.form['koltuk_no']
    fiyat = request.form['fiyat']

    sonuc = bilet_al_bl(mac_id, taraftar_id, koltuk_no, fiyat)
    
    if sonuc.startswith("BASARILI"):
        flash("Bilet başarıyla alındı!", "success")
    else:
        flash(sonuc, "danger")
        
    return redirect(url_for('maclar.mac_listesi'))