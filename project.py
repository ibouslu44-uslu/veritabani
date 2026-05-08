# project.py
from flask import Flask

# Rotaları (Blueprints) içeri aktarıyoruz
# Not: Dosya adlarınızın klasördekilerle tam eşleştiğinden emin olun.
from routes.maclar_route import maclar_bp
from routes.taraftarlar_route import taraftar_bp

app = Flask(__name__)

# GÜVENLİK NOTU: 
# secret_key, oturum (session) bilgilerini imzalamak için kullanılır.
# Flash mesajlarının ve kullanıcı oturumlarının çalışması için bu satır ZORUNLUDUR.
app.secret_key = 'super_gizli_futbol_anahtari' 

# Rotaları uygulamaya kaydediyoruz
# taraftar_bp içindeki '/' rotası artık ana giriş sayfamız olacak.
app.register_blueprint(taraftar_bp)
app.register_blueprint(maclar_bp)

if __name__ == '__main__':
    # debug=True modu, kodda değişiklik yaptıkça sunucuyu otomatik yeniler.
    app.run(debug=True)