"""
Модуль для формирования отчетов
"""
from database import Database
from datetime import datetime

class ReportGenerator:
    """Класс для генерации отчетов"""
    
    def __init__(self, db: Database):
        self.db = db
    
    def get_stock_report(self, min_quantity=None, section=None, sort_by='quantity', sort_order='DESC'):
        """
        Отчет по остаткам на складе
        Формируется из 2-х таблиц: stock_balance и materials
        Группировка по секциям склада
        Вычисляемые поля: стоимость запаса
        Итоговые данные: общее количество, общая стоимость
        """
        query = """
            SELECT 
                sc.warehouse_section,
                m.article,
                m.material_name,
                u.unit_short,
                sb.quantity,
                m.selling_price,
                (sb.quantity * m.selling_price) as total_value
            FROM stock_balance sb
            JOIN materials m ON sb.material_id = m.material_id
            JOIN units u ON m.unit_id = u.unit_id
            JOIN storage_cells sc ON sb.cell_id = sc.cell_id
            WHERE sb.quantity > 0
        """
        params = []
        
        if min_quantity:
            query += " AND sb.quantity >= %s"
            params.append(min_quantity)
        
        if section:
            query += " AND sc.warehouse_section = %s"
            params.append(section)
        
        query += f" ORDER BY {sort_by} {sort_order}"
        
        results = self.db.fetch_all(query, params)
        
        # Подсчет итогов
        total_quantity = sum(r[4] for r in results) if results else 0
        total_value = sum(r[6] for r in results) if results else 0
        
        return {
            'title': 'Отчет по остаткам на складе',
            'date': datetime.now().strftime('%d.%m.%Y %H:%M:%S'),
            'data': results,
            'total_quantity': total_quantity,
            'total_value': total_value
        }
    
    def get_supply_report(self, date_from=None, date_to=None, supplier_id=None, sort_by='supply_date', sort_order='DESC'):
        """
        Отчет по поставкам
        Формируется из 2-х таблиц: supplies и suppliers
        Группировка по поставщикам
        Вычисляемые поля: количество позиций, сумма поставки
        Итоговые данные: общая сумма поставок
        """
        query = """
            SELECT 
                sup.supply_id,
                sup.supply_date,
                s.supplier_name,
                COUNT(si.supply_item_id) as items_count,
                SUM(si.quantity) as total_quantity,
                sup.total_amount,
                sup.status
            FROM supplies sup
            JOIN suppliers s ON sup.supplier_id = s.supplier_id
            LEFT JOIN supply_items si ON sup.supply_id = si.supply_id
            WHERE 1=1
        """
        params = []
        
        if date_from:
            query += " AND sup.supply_date >= %s"
            params.append(date_from)
        
        if date_to:
            query += " AND sup.supply_date <= %s"
            params.append(date_to)
        
        if supplier_id:
            query += " AND s.supplier_id = %s"
            params.append(supplier_id)
        
        query += " GROUP BY sup.supply_id, sup.supply_date, s.supplier_name, sup.total_amount, sup.status"
        query += f" ORDER BY {sort_by} {sort_order}"
        
        results = self.db.fetch_all(query, params)
        
        total_amount = sum(r[5] for r in results) if results else 0
        
        return {
            'title': 'Отчет по поставкам',
            'date': datetime.now().strftime('%d.%m.%Y %H:%M:%S'),
            'data': results,
            'total_amount': total_amount
        }
    
    def get_issue_report(self, date_from=None, date_to=None, department=None, sort_by='issue_date', sort_order='DESC'):
        """
        Отчет по выдачам материалов
        Формируется из 2-х таблиц: issues и issue_items
        Группировка по отделам
        Вычисляемые поля: количество материалов, общая стоимость выдачи
        Итоговые данные: общее количество выданных материалов
        """
        query = """
            SELECT 
                i.issue_id,
                i.issue_date,
                i.employee,
                i.department,
                COUNT(ii.issue_item_id) as materials_count,
                SUM(ii.quantity) as total_quantity,
                i.document_number
            FROM issues i
            LEFT JOIN issue_items ii ON i.issue_id = ii.issue_id
            WHERE 1=1
        """
        params = []
        
        if date_from:
            query += " AND i.issue_date >= %s"
            params.append(date_from)
        
        if date_to:
            query += " AND i.issue_date <= %s"
            params.append(date_to)
        
        if department:
            query += " AND i.department LIKE %s"
            params.append(f'%{department}%')
        
        query += " GROUP BY i.issue_id, i.issue_date, i.employee, i.department, i.document_number"
        query += f" ORDER BY {sort_by} {sort_order}"
        
        results = self.db.fetch_all(query, params)
        
        total_materials = sum(r[4] for r in results) if results else 0
        total_quantity = sum(r[5] for r in results) if results else 0
        
        return {
            'title': 'Отчет по выдачам материалов',
            'date': datetime.now().strftime('%d.%m.%Y %H:%M:%S'),
            'data': results,
            'total_materials': total_materials,
            'total_quantity': total_quantity
        }