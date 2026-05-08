import mysql.connector

def get_db_connection():
    return mysql.connector.connect(
        host='127.0.0.1',
        user='root',       # Kendi kullanıcı adın
        password='1234',       # Kendi şifren
        database='mac_bilet'
    )