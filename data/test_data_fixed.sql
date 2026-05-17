-- =====================================================
-- ЗАПОЛНЕНИЕ БАЗЫ ДАННЫХ (исправленная версия)
-- =====================================================

-- Очистка таблиц
TRUNCATE TABLE issue_items CASCADE;
TRUNCATE TABLE issues CASCADE;
TRUNCATE TABLE supply_items CASCADE;
TRUNCATE TABLE supplies CASCADE;
TRUNCATE TABLE stock_balance CASCADE;
TRUNCATE TABLE materials CASCADE;
TRUNCATE TABLE storage_cells CASCADE;
TRUNCATE TABLE suppliers CASCADE;
TRUNCATE TABLE categories CASCADE;
TRUNCATE TABLE units CASCADE;

-- =====================================================
-- 1. ЕДИНИЦЫ ИЗМЕРЕНИЯ
-- =====================================================
INSERT INTO units (unit_name, unit_short) VALUES 
('Килограмм', 'кг'),
('Штука', 'шт'),
('Метр', 'м'),
('Квадратный метр', 'м2'),
('Кубический метр', 'м3'),
('Литр', 'л'),
('Упаковка', 'уп'),
('Комплект', 'компл');

-- =====================================================
-- 2. КАТЕГОРИИ
-- =====================================================
INSERT INTO categories (category_name, parent_category_id) VALUES 
('Сыпучие', NULL),
('Пиломатериалы', NULL),
('Крепеж', NULL),
('Инструменты', NULL),
('Лакокрасочные', NULL),
('Сантехника', NULL),
('Электрика', NULL);

-- Подкатегории
DO $$
DECLARE
    v_id INT;
BEGIN
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Сыпучие';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Цемент', v_id), ('Песок', v_id), ('Щебень', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Пиломатериалы';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Доска', v_id), ('Брус', v_id), ('Фанера', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Крепеж';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Гвозди', v_id), ('Саморезы', v_id), ('Анкеры', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Инструменты';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Ручной', v_id), ('Электро', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Лакокрасочные';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Краски', v_id), ('Эмали', v_id), ('Лаки', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Сантехника';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Трубы', v_id), ('Фитинги', v_id), ('Смесители', v_id);
    
    SELECT category_id INTO v_id FROM categories WHERE category_name = 'Электрика';
    INSERT INTO categories (category_name, parent_category_id) VALUES ('Кабель', v_id), ('Розетки', v_id), ('Автоматы', v_id);
END $$;

-- =====================================================
-- 3. ПОСТАВЩИКИ
-- =====================================================
INSERT INTO suppliers (supplier_name, phone, email, inn, rating) VALUES 
('ООО СтройРесурс', '+7(495)111-11-11', 'info@stroyresurs.ru', '770112345678', 5),
('ЗАО МастерСнаб', '+7(495)222-22-22', 'sales@mastersnab.ru', '770212345679', 4),
('ИП Петров', '+7(903)333-33-33', 'petrov@mail.ru', '123456789012', 3),
('ООО ТехноСтрой', '+7(495)444-44-44', 'info@technostroy.ru', '770312345670', 5),
('ООО Краски Мира', '+7(495)666-66-66', 'kraski@mail.ru', '770512345672', 5);

-- =====================================================
-- 4. СКЛАДСКИЕ ЯЧЕЙКИ
-- =====================================================
INSERT INTO storage_cells (cell_code, warehouse_section, max_capacity) VALUES 
('A-01', 'A', 1000), ('A-02', 'A', 1000), ('A-03', 'A', 1000),
('B-01', 'B', 500), ('B-02', 'B', 500), ('B-03', 'B', 500),
('C-01', 'C', 200), ('C-02', 'C', 200), ('C-03', 'C', 200),
('D-01', 'D', 100), ('D-02', 'D', 100),
('E-01', 'E', 300), ('E-02', 'E', 300);

-- =====================================================
-- 5. МАТЕРИАЛЫ
-- =====================================================
CREATE TEMP TABLE cat_temp AS SELECT category_id, category_name FROM categories;

INSERT INTO materials (article, material_name, category_id, unit_id, purchase_price, selling_price, min_stock) VALUES 
('CE001', 'Цемент М500', (SELECT category_id FROM cat_temp WHERE category_name = 'Цемент'), 1, 250.00, 320.00, 100),
('CE002', 'Цемент М400', (SELECT category_id FROM cat_temp WHERE category_name = 'Цемент'), 1, 220.00, 290.00, 100),
('PS001', 'Песок речной', (SELECT category_id FROM cat_temp WHERE category_name = 'Песок'), 1, 120.00, 180.00, 50),
('DS001', 'Доска 50x150', (SELECT category_id FROM cat_temp WHERE category_name = 'Доска'), 3, 450.00, 590.00, 50),
('BR001', 'Брус 100x100', (SELECT category_id FROM cat_temp WHERE category_name = 'Брус'), 3, 580.00, 750.00, 30),
('GV001', 'Гвозди', (SELECT category_id FROM cat_temp WHERE category_name = 'Гвозди'), 1, 80.00, 120.00, 10),
('SR001', 'Саморезы', (SELECT category_id FROM cat_temp WHERE category_name = 'Саморезы'), 7, 150.00, 220.00, 15),
('KR001', 'Краска белая', (SELECT category_id FROM cat_temp WHERE category_name = 'Краски'), 6, 380.00, 550.00, 15),
('TR001', 'Труба ПНД', (SELECT category_id FROM cat_temp WHERE category_name = 'Трубы'), 3, 1800.00, 2400.00, 5),
('KB001', 'Кабель ВВГ', (SELECT category_id FROM cat_temp WHERE category_name = 'Кабель'), 3, 2200.00, 3000.00, 4);

DROP TABLE cat_temp;

-- =====================================================
-- 6. ПОСТАВКИ
-- =====================================================
INSERT INTO supplies (supplier_id, supply_date, invoice_number, status) VALUES 
(1, '2024-02-01', 'INV-001', 'received'),
(1, '2024-02-15', 'INV-002', 'received'),
(2, '2024-02-05', 'SN-001', 'received'),
(3, '2024-02-10', 'IP-001', 'received'),
(4, '2024-02-12', 'TS-001', 'received'),
(5, '2024-02-14', 'KM-001', 'received');

-- =====================================================
-- 7. ДЕТАЛИ ПОСТАВОК
-- =====================================================
CREATE TEMP TABLE mat_temp AS SELECT material_id, article FROM materials;

INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 1, material_id, quantity, price FROM (VALUES
('CE001', 100, 240), ('CE002', 80, 210), ('PS001', 50, 115)
) AS s(article, quantity, price) JOIN mat_temp m ON m.article = s.article;

INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 2, material_id, quantity, price FROM (VALUES
('DS001', 40, 430), ('BR001', 20, 550), ('GV001', 30, 75)
) AS s(article, quantity, price) JOIN mat_temp m ON m.article = s.article;

INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 3, material_id, quantity, price FROM (VALUES
('SR001', 15, 140), ('KR001', 20, 360)
) AS s(article, quantity, price) JOIN mat_temp m ON m.article = s.article;

INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 4, material_id, quantity, price FROM (VALUES
('TR001', 5, 1750), ('KB001', 4, 2100)
) AS s(article, quantity, price) JOIN mat_temp m ON m.article = s.article;

DROP TABLE mat_temp;

-- =====================================================
-- 8. ОСТАТКИ (обновятся триггерами, но для начала добавим)
-- =====================================================
INSERT INTO stock_balance (material_id, cell_id, quantity) VALUES 
(1, 1, 100), (2, 1, 80), (3, 2, 50),
(4, 4, 40), (5, 5, 20), (6, 7, 30),
(7, 8, 15), (8, 12, 20), (9, 10, 5), (10, 11, 4);

-- =====================================================
-- 9. ВЫДАЧИ
-- =====================================================
INSERT INTO issues (issue_date, employee, department, document_number) VALUES 
('2024-02-02', 'Петров А.А.', 'Бригада 1', 'REQ-001'),
('2024-02-05', 'Иванов И.И.', 'Отдел отделки', 'REQ-002'),
('2024-02-10', 'Сидоров В.В.', 'Бригада 2', 'REQ-003');

-- =====================================================
-- 10. ДЕТАЛИ ВЫДАЧ
-- =====================================================
CREATE TEMP TABLE mat2_temp AS SELECT material_id, article FROM materials;
CREATE TEMP TABLE cell2_temp AS SELECT cell_id, cell_code FROM storage_cells;

INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 1, m.material_id, c.cell_id, q FROM (VALUES
('CE001', 'A-01', 10), ('PS001', 'A-02', 5), ('DS001', 'B-01', 3)
) AS s(article, cell_code, q)
JOIN mat2_temp m ON m.article = s.article
JOIN cell2_temp c ON c.cell_code = s.cell_code;

INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 2, m.material_id, c.cell_id, q FROM (VALUES
('KR001', 'E-01', 2), ('SR001', 'C-02', 3)
) AS s(article, cell_code, q)
JOIN mat2_temp m ON m.article = s.article
JOIN cell2_temp c ON c.cell_code = s.cell_code;

INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 3, m.material_id, c.cell_id, q FROM (VALUES
('CE002', 'A-01', 5), ('GV001', 'C-01', 10)
) AS s(article, cell_code, q)
JOIN mat2_temp m ON m.article = s.article
JOIN cell2_temp c ON c.cell_code = s.cell_code;

DROP TABLE mat2_temp;
DROP TABLE cell2_temp;

-- =====================================================
-- ПРОВЕРКА
-- =====================================================
SELECT 'units' as table_name, COUNT(*) FROM units UNION ALL
SELECT 'categories', COUNT(*) FROM categories UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers UNION ALL
SELECT 'storage_cells', COUNT(*) FROM storage_cells UNION ALL
SELECT 'materials', COUNT(*) FROM materials UNION ALL
SELECT 'supplies', COUNT(*) FROM supplies UNION ALL
SELECT 'supply_items', COUNT(*) FROM supply_items UNION ALL
SELECT 'issues', COUNT(*) FROM issues UNION ALL
SELECT 'issue_items', COUNT(*) FROM issue_items UNION ALL
SELECT 'stock_balance', COUNT(*) FROM stock_balance
ORDER BY table_name;