"""
Модуль пользовательского интерфейса
"""
import tkinter as tk
from tkinter import ttk, messagebox, simpledialog
from database import Database
from models import ALL_TABLES, get_table_by_name
from reports import ReportGenerator

class WarehouseApp:
    """Главное приложение"""
    
    def __init__(self, root):
        self.root = root
        self.root.title("Система учета строительных материалов")
        self.root.geometry("1200x700")
        
        # Подключение к БД
        self.db = Database(host='localhost', database='stroy_sklad', user='postgres', password='123')  # Укажите свой пароль
        if not self.db.connect():
            messagebox.showerror("Ошибка", "Не удалось подключиться к базе данных!")
            root.destroy()
            return
        
        self.report_gen = ReportGenerator(self.db)
        self.current_table = None
        self.current_page = 0
        self.page_size = 20
        self.filters = {}
        self.sort_by = None
        self.sort_order = 'ASC'
        
        self.setup_ui()
        self.load_table_list()
    
    def setup_ui(self):
        """Настройка интерфейса"""
        # Основной фрейм
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        # Левая панель - список таблиц
        left_frame = ttk.LabelFrame(main_frame, text="Таблицы", width=200)
        left_frame.pack(side=tk.LEFT, fill=tk.Y, padx=(0, 10))
        left_frame.pack_propagate(False)
        
        self.table_listbox = tk.Listbox(left_frame, font=('Arial', 10))
        self.table_listbox.pack(fill=tk.BOTH, expand=True, padx=5, pady=5)
        self.table_listbox.bind('<<ListboxSelect>>', self.on_table_select)
        
        # Правая панель - данные
        right_frame = ttk.Frame(main_frame)
        right_frame.pack(side=tk.RIGHT, fill=tk.BOTH, expand=True)
        
        # Панель инструментов
        toolbar = ttk.Frame(right_frame)
        toolbar.pack(fill=tk.X, pady=(0, 10))
        
        ttk.Button(toolbar, text="Добавить", command=self.add_record).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Редактировать", command=self.edit_record).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Удалить", command=self.delete_record).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Поиск", command=self.search_records).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Сброс фильтра", command=self.clear_filters).pack(side=tk.LEFT, padx=5)
        
        ttk.Separator(toolbar, orient=tk.VERTICAL).pack(side=tk.LEFT, fill=tk.Y, padx=10)
        
        ttk.Button(toolbar, text="Отчеты", command=self.show_reports_menu).pack(side=tk.LEFT, padx=5)
        
        # Таблица для отображения данных
        columns_frame = ttk.Frame(right_frame)
        columns_frame.pack(fill=tk.X, pady=(0, 5))
        
        ttk.Label(columns_frame, text="Поле сортировки:").pack(side=tk.LEFT, padx=5)
        self.sort_var = tk.StringVar()
        self.sort_combo = ttk.Combobox(columns_frame, textvariable=self.sort_var, width=20)
        self.sort_combo.pack(side=tk.LEFT, padx=5)
        
        ttk.Label(columns_frame, text="Порядок:").pack(side=tk.LEFT, padx=5)
        self.order_var = tk.StringVar(value="По возрастанию")
        self.order_combo = ttk.Combobox(columns_frame, textvariable=self.order_var, 
                                        values=["По возрастанию", "По убыванию"], width=15)
        self.order_combo.pack(side=tk.LEFT, padx=5)
        self.order_combo.bind('<<ComboboxSelected>>', lambda e: self.apply_sort())
        
        ttk.Button(columns_frame, text="Применить сортировку", command=self.apply_sort).pack(side=tk.LEFT, padx=10)
        
        # Treeview для данных
        tree_frame = ttk.Frame(right_frame)
        tree_frame.pack(fill=tk.BOTH, expand=True)
        
        self.tree = ttk.Treeview(tree_frame, show='headings')
        v_scroll = ttk.Scrollbar(tree_frame, orient=tk.VERTICAL, command=self.tree.yview)
        h_scroll = ttk.Scrollbar(tree_frame, orient=tk.HORIZONTAL, command=self.tree.xview)
        self.tree.configure(yscrollcommand=v_scroll.set, xscrollcommand=h_scroll.set)
        
        self.tree.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        v_scroll.pack(side=tk.RIGHT, fill=tk.Y)
        h_scroll.pack(side=tk.BOTTOM, fill=tk.X)
        
        # Панель пагинации
        pagination_frame = ttk.Frame(right_frame)
        pagination_frame.pack(fill=tk.X, pady=10)
        
        ttk.Button(pagination_frame, text="◀ Предыдущая", command=self.prev_page).pack(side=tk.LEFT, padx=5)
        self.page_label = ttk.Label(pagination_frame, text="Страница 1")
        self.page_label.pack(side=tk.LEFT, padx=20)
        ttk.Button(pagination_frame, text="Следующая ▶", command=self.next_page).pack(side=tk.LEFT, padx=5)
        
        # Статусная строка
        self.status_var = tk.StringVar(value="Готово")
        status_bar = ttk.Label(self.root, textvariable=self.status_var, relief=tk.SUNKEN, anchor=tk.W)
        status_bar.pack(side=tk.BOTTOM, fill=tk.X)
    
    def load_table_list(self):
        """Загрузить список таблиц"""
        self.table_listbox.delete(0, tk.END)
        for table in ALL_TABLES:
            self.table_listbox.insert(tk.END, table['display_name'])
    
    def on_table_select(self, event):
        selection = self.table_listbox.curselection()
        if selection:
            display_name = self.table_listbox.get(selection[0])
            for table in ALL_TABLES:
                if table['display_name'] == display_name:
                    self.current_table = table
                    self.current_page = 0
                    self.filters = {}
                    # Сбрасываем сортировку при смене таблицы
                    self.sort_by = None
                    self.sort_order = 'ASC'
                    self.sort_var.set('')
                    self.order_var.set('По возрастанию')
                    self.load_table_data()
                    self.update_sort_combo()
                    break
    
    def update_sort_combo(self):
        """Обновить список полей для сортировки"""
        if self.current_table:
            columns = [col['label'] for col in self.current_table['columns']]
            self.sort_combo['values'] = columns
    
    def load_table_data(self):
        """Загрузить данные текущей таблицы"""
        if not self.current_table:
            return
        
        offset = self.current_page * self.page_size
        order_by = None
        if self.sort_by:
            order_by = (self.sort_by, self.sort_order)
        
        data = self.db.get_table_data(
            self.current_table['name'],
            limit=self.page_size,
            offset=offset,
            order_by=order_by,
            filters=self.filters
        )
        
        # Обновляем Treeview
        self.tree.delete(*self.tree.get_children())
        
        # Устанавливаем колонки
        columns = self.current_table['columns']
        self.tree['columns'] = [col['name'] for col in columns]
        
        for col in columns:
            self.tree.heading(col['name'], text=col['label'])
            self.tree.column(col['name'], width=100, anchor='center')
        
        # Заполняем данными
        for row in data:
            self.tree.insert('', tk.END, values=row)
        
        self.status_var.set(f"Загружено {len(data)} записей")
        self.page_label.config(text=f"Страница {self.current_page + 1}")
    
    def add_record(self):
        """Добавить новую запись"""
        if not self.current_table:
            messagebox.showwarning("Внимание", "Выберите таблицу")
            return
        
        # Форма для ввода данных
        self.open_edit_form()
    
    def edit_record(self):
        """Редактировать запись"""
        selected = self.tree.selection()
        if not selected:
            messagebox.showwarning("Внимание", "Выберите запись для редактирования")
            return
        
        # Получаем ID записи
        values = self.tree.item(selected[0])['values']
        id_column = self.current_table['id_column']
        id_index = next(i for i, col in enumerate(self.current_table['columns']) if col['name'] == id_column)
        record_id = values[id_index]
        
        # Загружаем текущие данные
        query = f"SELECT * FROM {self.current_table['name']} WHERE {id_column} = %s"
        record = self.db.fetch_one(query, (record_id,))
        
        if record:
            self.open_edit_form(record_id, record)
    
    def open_edit_form(self, record_id=None, record=None):
        """Открыть форму редактирования"""
        form = tk.Toplevel(self.root)
        form.title("Редактирование записи" if record_id else "Добавление записи")
        form.geometry("400x500")
        
        entries = {}
        row = 0
        
        for i, col in enumerate(self.current_table['columns']):
            if col['name'] == self.current_table['id_column'] and record_id:
                continue  # Пропускаем ID при редактировании
            
            ttk.Label(form, text=col['label']).grid(row=row, column=0, padx=10, pady=5, sticky='e')
            
            # Получаем текущее значение
            current_value = record[i] if record and i < len(record) else ''
            
            # Создаем поле ввода
            if col['type'] == 'bool':
                var = tk.BooleanVar(value=current_value)
                entry = ttk.Checkbutton(form, variable=var)
            else:
                var = tk.StringVar(value=str(current_value) if current_value else '')
                entry = ttk.Entry(form, textvariable=var)
            
            entry.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            entries[col['name']] = var
            row += 1
        
        def save():
            # Собираем данные
            data = {}
            for col in self.current_table['columns']:
                if col['name'] == self.current_table['id_column'] and record_id:
                    continue
                
                val = entries[col['name']].get()
                if col['type'] == 'int' and val:
                    val = int(val)
                elif col['type'] == 'float' and val:
                    val = float(val)
                elif col['type'] == 'bool':
                    val = bool(val)
                elif not val:
                    val = None
                
                data[col['name']] = val
            
            # Сохраняем
            if record_id:
                self.db.update_record(self.current_table['name'], record_id, self.current_table['id_column'], data)
            else:
                self.db.insert_record(self.current_table['name'], data)
            
            form.destroy()
            self.load_table_data()
            messagebox.showinfo("Успех", "Запись сохранена")
        
        ttk.Button(form, text="Сохранить", command=save).grid(row=row, column=0, columnspan=2, pady=20)
    
    def delete_record(self):
        """Удалить запись"""
        selected = self.tree.selection()
        if not selected:
            messagebox.showwarning("Внимание", "Выберите запись для удаления")
            return
        
        if messagebox.askyesno("Подтверждение", "Удалить выбранную запись?\n\nВнимание! Если на эту запись есть ссылки в других таблицах, удаление будет запрещено."):
            values = self.tree.item(selected[0])['values']
            id_column = self.current_table['id_column']
            id_index = next(i for i, col in enumerate(self.current_table['columns']) if col['name'] == id_column)
            record_id = values[id_index]
            
            try:
                if self.db.delete_record(self.current_table['name'], record_id, id_column):
                    self.load_table_data()
                    messagebox.showinfo("Успех", "Запись удалена")
                else:
                    messagebox.showerror("Ошибка", "Не удалось удалить запись")
            except Exception as e:
                if "foreign key" in str(e).lower():
                    messagebox.showerror("Ошибка", "Невозможно удалить запись, так как на неё есть ссылки в других таблицах.\nСначала удалите связанные записи.")
                else:
                    messagebox.showerror("Ошибка", f"Ошибка при удалении: {e}")
    
    def search_records(self):
        """Поиск записей"""
        if not self.current_table:
            return
        
        # Диалог поиска
        search_dialog = tk.Toplevel(self.root)
        search_dialog.title("Поиск")
        search_dialog.geometry("300x200")
        
        ttk.Label(search_dialog, text="Поле:").pack(pady=5)
        fields = [col['label'] for col in self.current_table['columns']]
        field_var = tk.StringVar()
        field_combo = ttk.Combobox(search_dialog, textvariable=field_var, values=fields)
        field_combo.pack(pady=5)
        
        ttk.Label(search_dialog, text="Значение:").pack(pady=5)
        value_entry = ttk.Entry(search_dialog)
        value_entry.pack(pady=5)
        
        def do_search():
            field_name = field_var.get()
            if field_name and value_entry.get():
                # Находим реальное имя колонки
                for col in self.current_table['columns']:
                    if col['label'] == field_name:
                        self.filters = {col['name']: value_entry.get()}
                        self.current_page = 0
                        self.load_table_data()
                        search_dialog.destroy()
                        return
            messagebox.showwarning("Внимание", "Заполните все поля")
        
        ttk.Button(search_dialog, text="Найти", command=do_search).pack(pady=10)
    
    def clear_filters(self):
        """Сбросить фильтр"""
        self.filters = {}
        self.current_page = 0
        self.load_table_data()
    
    def apply_sort(self):
        if not self.current_table or not self.sort_var.get():
            return
        
        # Находим реальное имя колонки
        found = False
        for col in self.current_table['columns']:
            if col['label'] == self.sort_var.get():
                self.sort_by = col['name']
                found = True
                break
        
        if not found:
            # Если выбранное поле не найдено (например, осталось от другой таблицы)
            self.sort_by = None
            self.sort_var.set('')
            return
        
        self.sort_order = 'DESC' if self.order_var.get() == "По убыванию" else 'ASC'
        self.current_page = 0
        self.load_table_data()
    
    def prev_page(self):
        """Предыдущая страница"""
        if self.current_page > 0:
            self.current_page -= 1
            self.load_table_data()
    
    def next_page(self):
        """Следующая страница"""
        self.current_page += 1
        self.load_table_data()
    
    def show_reports_menu(self):
        """Показать меню отчетов"""
        menu = tk.Toplevel(self.root)
        menu.title("Отчеты")
        menu.geometry("400x300")
        
        ttk.Label(menu, text="Выберите отчет:", font=('Arial', 12, 'bold')).pack(pady=10)
        
        ttk.Button(menu, text="Отчет по остаткам на складе", 
                   command=lambda: self.show_report_dialog('stock')).pack(pady=5, fill=tk.X, padx=20)
        ttk.Button(menu, text="Отчет по поставкам", 
                   command=lambda: self.show_report_dialog('supply')).pack(pady=5, fill=tk.X, padx=20)
        ttk.Button(menu, text="Отчет по выдачам материалов", 
                   command=lambda: self.show_report_dialog('issue')).pack(pady=5, fill=tk.X, padx=20)
    
    def show_report_dialog(self, report_type):
        """Показать диалог параметров отчета"""
        dialog = tk.Toplevel(self.root)
        dialog.title("Параметры отчета")
        dialog.geometry("450x400")
        
        params = {}
        row = 0
        
        if report_type == 'stock':
            ttk.Label(dialog, text="Отчет по остаткам на складе", font=('Arial', 12, 'bold')).grid(row=row, column=0, columnspan=2, pady=10)
            row += 1
            
            ttk.Label(dialog, text="Мин. количество:").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            min_qty = ttk.Entry(dialog)
            min_qty.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['min_qty'] = min_qty
            row += 1
            
            ttk.Label(dialog, text="Секция склада:").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            section = ttk.Combobox(dialog, values=['A', 'B', 'C', 'D', 'E', 'F'])
            section.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['section'] = section
            row += 1
            
        elif report_type == 'supply':
            ttk.Label(dialog, text="Отчет по поставкам", font=('Arial', 12, 'bold')).grid(row=row, column=0, columnspan=2, pady=10)
            row += 1
            
            ttk.Label(dialog, text="Дата от (ГГГГ-ММ-ДД):").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            date_from = ttk.Entry(dialog)
            date_from.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['date_from'] = date_from
            row += 1
            
            ttk.Label(dialog, text="Дата до (ГГГГ-ММ-ДД):").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            date_to = ttk.Entry(dialog)
            date_to.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['date_to'] = date_to
            row += 1
            
            # Получаем список поставщиков
            suppliers = self.db.fetch_all("SELECT supplier_id, supplier_name FROM suppliers")
            ttk.Label(dialog, text="Поставщик:").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            supplier = ttk.Combobox(dialog, values=[f"{s[0]} - {s[1]}" for s in suppliers])
            supplier.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['supplier'] = supplier
            row += 1
            
        elif report_type == 'issue':
            ttk.Label(dialog, text="Отчет по выдачам", font=('Arial', 12, 'bold')).grid(row=row, column=0, columnspan=2, pady=10)
            row += 1
            
            ttk.Label(dialog, text="Дата от (ГГГГ-ММ-ДД):").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            date_from = ttk.Entry(dialog)
            date_from.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['date_from'] = date_from
            row += 1
            
            ttk.Label(dialog, text="Дата до (ГГГГ-ММ-ДД):").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            date_to = ttk.Entry(dialog)
            date_to.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['date_to'] = date_to
            row += 1
            
            ttk.Label(dialog, text="Отдел:").grid(row=row, column=0, padx=10, pady=5, sticky='e')
            department = ttk.Entry(dialog)
            department.grid(row=row, column=1, padx=10, pady=5, sticky='w')
            params['department'] = department
            row += 1
        
        def generate():
            if report_type == 'stock':
                report = self.report_gen.get_stock_report(
                    min_quantity=int(params['min_qty'].get()) if params['min_qty'].get() else None,
                    section=params['section'].get() if params['section'].get() else None,
                    sort_by='quantity',
                    sort_order='DESC'
                )
            elif report_type == 'supply':
                supplier_val = params['supplier'].get()
                supplier_id = int(supplier_val.split(' - ')[0]) if supplier_val else None
                report = self.report_gen.get_supply_report(
                    date_from=params['date_from'].get() if params['date_from'].get() else None,
                    date_to=params['date_to'].get() if params['date_to'].get() else None,
                    supplier_id=supplier_id,
                    sort_by='supply_date',
                    sort_order='DESC'
                )
            elif report_type == 'issue':
                report = self.report_gen.get_issue_report(
                    date_from=params['date_from'].get() if params['date_from'].get() else None,
                    date_to=params['date_to'].get() if params['date_to'].get() else None,
                    department=params['department'].get() if params['department'].get() else None,
                    sort_by='issue_date',
                    sort_order='DESC'
                )
            
            dialog.destroy()
            self.show_report(report, report_type)
        
        ttk.Button(dialog, text="Сформировать отчет", command=generate).grid(row=row, column=0, columnspan=2, pady=20)
    
    def show_report(self, report, report_type):
        """Показать отчет в новом окне"""
        report_window = tk.Toplevel(self.root)
        report_window.title(report['title'])
        report_window.geometry("1000x500")
        
        # Информация об отчете
        info_frame = ttk.Frame(report_window)
        info_frame.pack(fill=tk.X, padx=10, pady=10)
        
        ttk.Label(info_frame, text=report['title'], font=('Arial', 14, 'bold')).pack()
        ttk.Label(info_frame, text=f"Дата формирования: {report['date']}").pack()
        
        # Данные отчета
        tree = ttk.Treeview(report_window, show='headings')
        scrollbar = ttk.Scrollbar(report_window, orient=tk.VERTICAL, command=tree.yview)
        tree.configure(yscrollcommand=scrollbar.set)
        
        tree.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=10, pady=10)
        scrollbar.pack(side=tk.RIGHT, fill=tk.Y, pady=10)
        
        # Настраиваем колонки в зависимости от типа отчета
        if report_type == 'stock':
            columns = ['Секция', 'Артикул', 'Материал', 'Ед.изм', 'Количество', 'Цена', 'Стоимость']
            tree['columns'] = columns
            for col in columns:
                tree.heading(col, text=col)
                tree.column(col, width=120)
            
            for row in report['data']:
                tree.insert('', tk.END, values=list(row))
            
            # Итоги
            total_frame = ttk.Frame(report_window)
            total_frame.pack(fill=tk.X, padx=10, pady=10)
            ttk.Label(total_frame, text=f"Итого количество: {report['total_quantity']:.2f}", font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=20)
            ttk.Label(total_frame, text=f"Общая стоимость: {report['total_value']:.2f} руб.", font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=20)
            
        elif report_type == 'supply':
            columns = ['ID', 'Дата', 'Поставщик', 'Позиций', 'Кол-во', 'Сумма', 'Статус']
            tree['columns'] = columns
            for col in columns:
                tree.heading(col, text=col)
                tree.column(col, width=120)
            
            for row in report['data']:
                tree.insert('', tk.END, values=list(row))
            
            total_frame = ttk.Frame(report_window)
            total_frame.pack(fill=tk.X, padx=10, pady=10)
            ttk.Label(total_frame, text=f"Общая сумма поставок: {report['total_amount']:.2f} руб.", font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=20)
            
        elif report_type == 'issue':
            columns = ['ID', 'Дата', 'Сотрудник', 'Отдел', 'Позиций', 'Кол-во', 'Документ']
            tree['columns'] = columns
            for col in columns:
                tree.heading(col, text=col)
                tree.column(col, width=120)
            
            for row in report['data']:
                tree.insert('', tk.END, values=list(row))
            
            total_frame = ttk.Frame(report_window)
            total_frame.pack(fill=tk.X, padx=10, pady=10)
            ttk.Label(total_frame, text=f"Всего позиций: {report['total_materials']}", font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=20)
            ttk.Label(total_frame, text=f"Общее количество: {report['total_quantity']:.2f}", font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=20)