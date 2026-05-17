"""
Модели данных для работы с таблицами
"""
from dataclasses import dataclass
from datetime import date
from typing import Optional, List, Dict, Any

@dataclass
class Unit:
    """Единица измерения"""
    unit_id: Optional[int]
    unit_name: str
    unit_short: str
    
    @staticmethod
    def get_table_info():
        return {
            'name': 'units',
            'id_column': 'unit_id',
            'display_name': 'Единицы измерения',
            'columns': [
                {'name': 'unit_id', 'label': 'ID', 'type': 'int', 'editable': False},
                {'name': 'unit_name', 'label': 'Название', 'type': 'str', 'editable': True},
                {'name': 'unit_short', 'label': 'Сокращение', 'type': 'str', 'editable': True}
            ]
        }

@dataclass
class Category:
    """Категория материала"""
    category_id: Optional[int]
    category_name: str
    parent_category_id: Optional[int]
    
    @staticmethod
    def get_table_info():
        return {
            'name': 'categories',
            'id_column': 'category_id',
            'display_name': 'Категории',
            'columns': [
                {'name': 'category_id', 'label': 'ID', 'type': 'int', 'editable': False},
                {'name': 'category_name', 'label': 'Название', 'type': 'str', 'editable': True},
                {'name': 'parent_category_id', 'label': 'Родительская категория', 'type': 'int', 'editable': True}
            ]
        }

@dataclass
class Supplier:
    """Поставщик"""
    supplier_id: Optional[int]
    supplier_name: str
    phone: Optional[str]
    email: Optional[str]
    inn: Optional[str]
    rating: Optional[int]
    
    @staticmethod
    def get_table_info():
        return {
            'name': 'suppliers',
            'id_column': 'supplier_id',
            'display_name': 'Поставщики',
            'columns': [
                {'name': 'supplier_id', 'label': 'ID', 'type': 'int', 'editable': False},
                {'name': 'supplier_name', 'label': 'Название', 'type': 'str', 'editable': True},
                {'name': 'phone', 'label': 'Телефон', 'type': 'str', 'editable': True},
                {'name': 'email', 'label': 'Email', 'type': 'str', 'editable': True},
                {'name': 'inn', 'label': 'ИНН', 'type': 'str', 'editable': True},
                {'name': 'rating', 'label': 'Рейтинг (1-5)', 'type': 'int', 'editable': True}
            ]
        }

@dataclass
class StorageCell:
    """Складская ячейка"""
    cell_id: Optional[int]
    cell_code: str
    warehouse_section: str
    max_capacity: Optional[float]
    current_load: Optional[float]
    
    @staticmethod
    def get_table_info():
        return {
            'name': 'storage_cells',
            'id_column': 'cell_id',
            'display_name': 'Складские ячейки',
            'columns': [
                {'name': 'cell_id', 'label': 'ID', 'type': 'int', 'editable': False},
                {'name': 'cell_code', 'label': 'Код ячейки', 'type': 'str', 'editable': True},
                {'name': 'warehouse_section', 'label': 'Секция', 'type': 'str', 'editable': True},
                {'name': 'max_capacity', 'label': 'Макс. вместимость', 'type': 'float', 'editable': True},
                {'name': 'current_load', 'label': 'Текущая загрузка', 'type': 'float', 'editable': True}
            ]
        }

@dataclass
class Material:
    """Материал"""
    material_id: Optional[int]
    article: str
    material_name: str
    category_id: Optional[int]
    unit_id: int
    purchase_price: Optional[float]
    selling_price: Optional[float]
    min_stock: Optional[float]
    is_active: bool
    
    @staticmethod
    def get_table_info():
        return {
            'name': 'materials',
            'id_column': 'material_id',
            'display_name': 'Материалы',
            'columns': [
                {'name': 'material_id', 'label': 'ID', 'type': 'int', 'editable': False},
                {'name': 'article', 'label': 'Артикул', 'type': 'str', 'editable': True},
                {'name': 'material_name', 'label': 'Название', 'type': 'str', 'editable': True},
                {'name': 'category_id', 'label': 'Категория ID', 'type': 'int', 'editable': True},
                {'name': 'unit_id', 'label': 'Ед. измерения ID', 'type': 'int', 'editable': True},
                {'name': 'purchase_price', 'label': 'Цена закупки', 'type': 'float', 'editable': True},
                {'name': 'selling_price', 'label': 'Цена продажи', 'type': 'float', 'editable': True},
                {'name': 'min_stock', 'label': 'Мин. остаток', 'type': 'float', 'editable': True},
                {'name': 'is_active', 'label': 'Активен', 'type': 'bool', 'editable': True}
            ]
        }

# Список всех таблиц для работы в приложении
ALL_TABLES = [
    Unit.get_table_info(),
    Category.get_table_info(),
    Supplier.get_table_info(),
    StorageCell.get_table_info(),
    Material.get_table_info()
]

def get_table_by_name(table_name: str) -> Dict[str, Any]:
    """Получить информацию о таблице по имени"""
    for table in ALL_TABLES:
        if table['name'] == table_name:
            return table
    return None