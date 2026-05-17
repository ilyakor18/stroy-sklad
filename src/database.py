"""
Модуль для работы с базой данных
"""
import psycopg2
from psycopg2 import Error, sql
from contextlib import contextmanager

class Database:
    """Класс для управления подключением к БД"""
    
    def __init__(self, host='localhost', database='stroy-sklad', user='postgres', password='postgres'):
        self.config = {
            'host': host,
            'database': database,
            'user': user,
            'password': password
        }
        self.conn = None
    
    def connect(self):
        """Установить соединение с БД"""
        try:
            self.conn = psycopg2.connect(**self.config)
            return True
        except Error as e:
            print(f"Ошибка подключения: {e}")
            return False
    
    def disconnect(self):
        """Закрыть соединение"""
        if self.conn:
            self.conn.close()
    
    @contextmanager
    def cursor(self):
        """Контекстный менеджер для курсора"""
        if not self.conn or self.conn.closed:
            self.connect()
        cur = self.conn.cursor()
        try:
            yield cur
            self.conn.commit()
        except Exception as e:
            self.conn.rollback()
            raise e
        finally:
            cur.close()
    
    def execute_query(self, query, params=None, fetch=False):
        """Выполнить SQL-запрос"""
        with self.cursor() as cur:
            cur.execute(query, params or ())
            if fetch:
                return cur.fetchall()
            return cur.rowcount if cur.rowcount else 0
    
    def fetch_one(self, query, params=None):
        """Получить одну запись"""
        with self.cursor() as cur:
            cur.execute(query, params or ())
            return cur.fetchone()
    
    def fetch_all(self, query, params=None):
        """Получить все записи"""
        with self.cursor() as cur:
            cur.execute(query, params or ())
            return cur.fetchall()
    
    def get_table_columns(self, table_name):
        """Получить список колонок таблицы"""
        query = """
            SELECT column_name, data_type, is_nullable
            FROM information_schema.columns
            WHERE table_name = %s AND table_schema = 'public'
            ORDER BY ordinal_position
        """
        return self.fetch_all(query, (table_name,))
    
    def get_table_data(self, table_name, limit=100, offset=0, order_by=None, filters=None):
        """Получить данные таблицы с пагинацией и фильтрацией"""
        query = f'SELECT * FROM {table_name}'
        params = []
        
        # Фильтры
        if filters:
            conditions = []
            for col, val in filters.items():
                conditions.append(f'{col}::text ILIKE %s')
                params.append(f'%{val}%')
            query += ' WHERE ' + ' AND '.join(conditions)
        
        # Сортировка
        if order_by:
            query += f' ORDER BY {order_by[0]} {order_by[1]}'
        
        # Пагинация
        query += ' LIMIT %s OFFSET %s'
        params.extend([limit, offset])
        
        return self.fetch_all(query, params)
    
    def insert_record(self, table_name, data):
        """Вставить запись в таблицу"""
        columns = ', '.join(data.keys())
        placeholders = ', '.join(['%s'] * len(data))
        query = f'INSERT INTO {table_name} ({columns}) VALUES ({placeholders}) RETURNING *'
        return self.fetch_all(query, list(data.values()))
    
    def update_record(self, table_name, record_id, id_column, data):
        """Обновить запись в таблице"""
        set_clause = ', '.join([f'{k} = %s' for k in data.keys()])
        query = f'UPDATE {table_name} SET {set_clause} WHERE {id_column} = %s RETURNING *'
        params = list(data.values()) + [record_id]
        return self.fetch_all(query, params)
    
    def delete_record(self, table_name, record_id, id_column):
        """Удалить запись из таблицы"""
        query = f'DELETE FROM {table_name} WHERE {id_column} = %s RETURNING {id_column}'
        try:
            result = self.fetch_all(query, (record_id,))
            return len(result) > 0
        except Exception as e:
            # Пробрасываем исключение дальше для обработки в ui
            raise e