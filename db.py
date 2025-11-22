import mysql.connector
from .config import DB_CONFIG

class DB:
    def __init__(self):
        self.cnx = mysql.connector.connect(**DB_CONFIG)
        self.cur = self.cnx.cursor(dictionary=True)

    def q(self, sql, params=None):  # SELECT
        self.cur.execute(sql, params or [])
        return self.cur.fetchall()

    def x(self, sql, params=None):  # INSERT/UPDATE/DELETE
        self.cur.execute(sql, params or [])
        self.cnx.commit()
        return self.cur.rowcount

    def call(self, name, args=()):
        self.cur.callproc(name, args)
        rows = []
        for rs in self.cur.stored_results():
            rows.extend(rs.fetchall())
        return rows

    def close(self):
        self.cur.close()
        self.cnx.close()
