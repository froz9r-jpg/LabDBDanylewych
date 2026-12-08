import pymysql

for p in ["Igorhack13", "", "root", "password", "1234"]:
    try:
        pymysql.connect(host="localhost", user="root", password=p).close()
        print(f"Пароль {p!r} ПІДХОДИТЬ")
        break
    except Exception as e:
        print(f"Пароль {p!r} не підходить: {e}")