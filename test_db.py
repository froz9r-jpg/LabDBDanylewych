
import pymysql

from my_project import config

try:
    pymysql.connect(host=config.DB_HOST, port=int(config.DB_PORT),
                    user=config.DB_USER, password=config.DB_PASSWORD).close()
    print("Підключення до MySQL успішне")
except Exception as e:
    print(f"Не вдалося підключитись: {e}")
