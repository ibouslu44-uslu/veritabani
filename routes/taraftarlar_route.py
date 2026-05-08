from flask import Blueprint, render_template, request, redirect, url_for, flash, session
from businesslayer.taraftarlar_bl import taraftar_kaydi_yap_bl, taraftar_giris_yap_bl

taraftar_bp = Blueprint('taraftar', __name__)

@taraftar_bp.route('/', methods=['GET', 'POST'])
def login():
    # Eğer zaten giriş yapmışsa, maçlar sayfasına yönlendir
    if 'taraftar_id' in session:
        return redirect(url_for('maclar.mac_listesi'))

    if request.method == 'POST':
        tc_no = request.form['tc_no']
        sifre = request.form['sifre']
        
        sonuc = taraftar_giris_yap_bl(tc_no, sifre)
        
        if sonuc['durum']:
            # Oturum (Session) başlatılıyor
            session['taraftar_id'] = sonuc['taraftar_id']
            session['ad'] = sonuc['ad']
            return redirect(url_for('maclar.mac_listesi'))
        else:
            flash(sonuc['mesaj'], "danger")

    return render_template('login.html')

@taraftar_bp.route('/kayit', methods=['GET', 'POST'])
def kayit():
    if request.method == 'POST':
        ad = request.form['ad']
        soyad = request.form['soyad']
        tc_no = request.form['tc_no']
        telefon = request.form['telefon']
        sifre = request.form['sifre']

        sonuc = taraftar_kaydi_yap_bl(ad, soyad, tc_no, telefon, sifre)
        
        if sonuc.startswith("BASARILI"):
            flash("Kayıt başarılı! Şimdi giriş yapabilirsiniz.", "success")
            return redirect(url_for('taraftar.login'))
        else:
            flash(sonuc, "danger")

    return render_template('kayit.html')

@taraftar_bp.route('/cikis')
def cikis():
    session.clear() # Oturumu kapatır
    flash("Başarıyla çıkış yapıldı.", "info")
    return redirect(url_for('taraftar.login'))