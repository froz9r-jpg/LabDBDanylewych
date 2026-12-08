
import pathlib
import sys

import pymysql

from my_project import config

BASE = pathlib.Path(__file__).parent
FILES = ["schema.sql", "data.sql", "stored_programs.sql"]


def split_statements(sql: str):
    """Розбиває SQL на команди з урахуванням рядків DELIMITER."""
    delimiter = ";"
    buf, out = [], []
    for line in sql.splitlines():
        stripped = line.strip()
        if stripped.upper().startswith("DELIMITER "):
            delimiter = stripped.split(None, 1)[1]
            continue
        if not buf and (not stripped or stripped.startswith("--")):
            continue
        buf.append(line)
        if stripped.endswith(delimiter):
            stmt = "\n".join(buf).rstrip()
            stmt = stmt[: -len(delimiter)].strip()
            if stmt:
                out.append(stmt)
            buf = []
    tail = "\n".join(buf).strip()
    if tail:
        out.append(tail)
    return out


def main():
    conn = pymysql.connect(
        host=config.DB_HOST, port=int(config.DB_PORT),
        user=config.DB_USER, password=config.DB_PASSWORD,
        charset="utf8mb4", autocommit=True,
    )
    cur = conn.cursor()
    for name in FILES:
        stmts = split_statements((BASE / name).read_text(encoding="utf-8"))
        print(f"{name}: {len(stmts)} команд")
        for s in stmts:
            try:
                cur.execute(s)
            except Exception as e:
                print(f"\nПомилка у {name}:\n{s[:300]}\n-> {e}")
                sys.exit(1)
    conn.close()
    print("Готово: БД створена, дані й збережені програми завантажені.")


if __name__ == "__main__":
    main()
