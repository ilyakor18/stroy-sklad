-- 1. ЕДИНИЦЫ ИЗМЕРЕНИЯ (units)

INSERT INTO units (unit_name, unit_short) VALUES 
('Килограмм', 'кг'),
('Штука', 'шт'),
('Метр', 'м'),
('Квадратный метр', 'м²'),
('Кубический метр', 'м³'),
('Литр', 'л'),
('Упаковка', 'уп'),
('Комплект', 'компл');


-- 2. КАТЕГОРИИ МАТЕРИАЛОВ (categories)

-- Основные категории
INSERT INTO categories (category_name, parent_category_id) VALUES 
('Сыпучие материалы', NULL),
('Пиломатериалы', NULL),
('Крепеж', NULL),
('Инструменты', NULL),
('Лакокрасочные', NULL),
('Сантехника', NULL),
('Электрика', NULL),
('Отделочные материалы', NULL);

-- Получаем ID основных категорий через подзапросы
DO $$
DECLARE
    v_sypuchie_id INT;
    v_pilomaterialy_id INT;
    v_krepezh_id INT;
    v_instrumenty_id INT;
    v_lakokrasochnye_id INT;
    v_santehnika_id INT;
    v_elektrika_id INT;
    v_otdelochnye_id INT;
BEGIN
    -- Получаем ID категорий
    SELECT category_id INTO v_sypuchie_id FROM categories WHERE category_name = 'Сыпучие материалы';
    SELECT category_id INTO v_pilomaterialy_id FROM categories WHERE category_name = 'Пиломатериалы';
    SELECT category_id INTO v_krepezh_id FROM categories WHERE category_name = 'Крепеж';
    SELECT category_id INTO v_instrumenty_id FROM categories WHERE category_name = 'Инструменты';
    SELECT category_id INTO v_lakokrasochnye_id FROM categories WHERE category_name = 'Лакокрасочные';
    SELECT category_id INTO v_santehnika_id FROM categories WHERE category_name = 'Сантехника';
    SELECT category_id INTO v_elektrika_id FROM categories WHERE category_name = 'Электрика';
    SELECT category_id INTO v_otdelochnye_id FROM categories WHERE category_name = 'Отделочные материалы';
    
    -- Подкатегории для Сыпучих материалов
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Цемент', v_sypuchie_id),
    ('Песок', v_sypuchie_id),
    ('Щебень', v_sypuchie_id),
    ('Гипс', v_sypuchie_id),
    ('Штукатурка', v_sypuchie_id);
    
    -- Подкатегории для Пиломатериалов
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Доска обрезная', v_pilomaterialy_id),
    ('Брус', v_pilomaterialy_id),
    ('Фанера', v_pilomaterialy_id),
    ('Вагонка', v_pilomaterialy_id);
    
    -- Подкатегории для Крепежа
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Гвозди', v_krepezh_id),
    ('Саморезы', v_krepezh_id),
    ('Анкеры', v_krepezh_id),
    ('Болты', v_krepezh_id),
    ('Дюбели', v_krepezh_id);
    
    -- Подкатегории для Инструментов
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Ручной инструмент', v_instrumenty_id),
    ('Электроинструмент', v_instrumenty_id),
    ('Измерительный инструмент', v_instrumenty_id);
    
    -- Подкатегории для Лакокрасочных
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Краски', v_lakokrasochnye_id),
    ('Эмали', v_lakokrasochnye_id),
    ('Лаки', v_lakokrasochnye_id),
    ('Растворители', v_lakokrasochnye_id);
    
    -- Подкатегории для Сантехники
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Трубы', v_santehnika_id),
    ('Фитинги', v_santehnika_id),
    ('Смесители', v_santehnika_id),
    ('Запорная арматура', v_santehnika_id);
    
    -- Подкатегории для Электрики
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Кабель', v_elektrika_id),
    ('Розетки', v_elektrika_id),
    ('Выключатели', v_elektrika_id),
    ('Автоматы', v_elektrika_id);
    
    -- Подкатегории для Отделочных материалов
    INSERT INTO categories (category_name, parent_category_id) VALUES 
    ('Обои', v_otdelochnye_id),
    ('Плитка', v_otdelochnye_id),
    ('Клей', v_otdelochnye_id),
    ('Грунтовка', v_otdelochnye_id);
END $$;


-- 3. ПОСТАВЩИКИ (suppliers)

INSERT INTO suppliers (supplier_name, phone, email, inn, rating) VALUES 
('ООО "СтройРесурс"', '+7(495)111-11-11', 'info@stroyresurs.ru', '770112345678', 5),
('ЗАО "МастерСнаб"', '+7(495)222-22-22', 'sales@mastersnab.ru', '770212345679', 4),
('ИП "Петров А.И."', '+7(903)333-33-33', 'petrov@mail.ru', '123456789012', 3),
('ООО "ТехноСтрой"', '+7(495)444-44-44', 'info@technostroy.ru', '770312345670', 5),
('АО "МеталлКом"', '+7(495)555-55-55', 'metalcom@bk.ru', '770412345671', 4),
('ООО "Краски Мира"', '+7(495)666-66-66', 'kraski@mail.ru', '770512345672', 5),
('ЗАО "СантехКомплект"', '+7(495)777-77-77', 'santeh@yandex.ru', '770612345673', 4),
('ООО "ЭлектроМаркет"', '+7(495)888-88-88', 'electro@mail.ru', '770712345674', 3);


-- 4. СКЛАДСКИЕ ЯЧЕЙКИ (storage_cells)

INSERT INTO storage_cells (cell_code, warehouse_section, max_capacity, current_load) VALUES 
-- Секция A (сыпучие)
('A-01', 'A', 1000, 0),
('A-02', 'A', 1000, 0),
('A-03', 'A', 1000, 0),
('A-04', 'A', 1000, 0),
('A-05', 'A', 1000, 0),

-- Секция B (пиломатериалы)
('B-01', 'B', 500, 0),
('B-02', 'B', 500, 0),
('B-03', 'B', 500, 0),
('B-04', 'B', 500, 0),
('B-05', 'B', 500, 0),

-- Секция C (крепеж и мелочь)
('C-01', 'C', 200, 0),
('C-02', 'C', 200, 0),
('C-03', 'C', 200, 0),
('C-04', 'C', 200, 0),
('C-05', 'C', 200, 0),

-- Секция D (инструменты)
('D-01', 'D', 100, 0),
('D-02', 'D', 100, 0),

-- Секция E (лакокрасочные)
('E-01', 'E', 300, 0),
('E-02', 'E', 300, 0),
('E-03', 'E', 300, 0),

-- Секция F (крупногабарит)
('F-01', 'F', 50, 0),
('F-02', 'F', 50, 0);


-- 5. МАТЕРИАЛЫ (materials)

-- Создаем временную таблицу с ID категорий
CREATE TEMP TABLE cat_ids AS
SELECT category_id, category_name FROM categories;

-- Вставляем материалы
INSERT INTO materials (article, material_name, category_id, unit_id, purchase_price, selling_price, min_stock, is_active) 
SELECT * FROM (VALUES
-- Цемент и сыпучие
('CE001', 'Цемент М500 (50кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Цемент'), 1, 250.00, 320.00, 100, true),
('CE002', 'Цемент М400 (50кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Цемент'), 1, 220.00, 290.00, 100, true),
('PS001', 'Песок речной (мешок 40кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Песок'), 1, 120.00, 180.00, 50, true),
('PS002', 'Песок карьерный (мешок 40кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Песок'), 1, 90.00, 140.00, 50, true),
('SH001', 'Щебень гранитный 20-40 (мешок 40кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Щебень'), 1, 180.00, 250.00, 50, true),
('GP001', 'Гипс строительный (30кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Гипс'), 1, 200.00, 280.00, 30, true),
('SHK001', 'Штукатурка гипсовая (30кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Штукатурка'), 1, 280.00, 380.00, 40, true),

-- Пиломатериалы
('DS001', 'Доска обрезная 50х150х6000', (SELECT category_id FROM cat_ids WHERE category_name = 'Доска обрезная'), 3, 450.00, 590.00, 50, true),
('DS002', 'Доска обрезная 40х100х6000', (SELECT category_id FROM cat_ids WHERE category_name = 'Доска обрезная'), 3, 320.00, 440.00, 50, true),
('BR001', 'Брус 100х100х6000', (SELECT category_id FROM cat_ids WHERE category_name = 'Брус'), 3, 580.00, 750.00, 30, true),
('FN001', 'Фанера ФК 1525х1525 10мм', (SELECT category_id FROM cat_ids WHERE category_name = 'Фанера'), 4, 520.00, 680.00, 20, true),
('VG001', 'Вагонка сосна 12.5х96х3000', (SELECT category_id FROM cat_ids WHERE category_name = 'Вагонка'), 4, 180.00, 250.00, 40, true),

-- Крепеж
('GV001', 'Гвозди строительные 100мм (1кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Гвозди'), 1, 80.00, 120.00, 10, true),
('SR001', 'Саморезы по дереву 50мм (упак 200шт)', (SELECT category_id FROM cat_ids WHERE category_name = 'Саморезы'), 7, 150.00, 220.00, 15, true),
('AN001', 'Анкер клиновой 10х100 (10шт)', (SELECT category_id FROM cat_ids WHERE category_name = 'Анкеры'), 7, 180.00, 260.00, 5, true),
('BL001', 'Болт с гайкой М10х50 (50шт)', (SELECT category_id FROM cat_ids WHERE category_name = 'Болты'), 7, 250.00, 350.00, 8, true),
('DB001', 'Дюбель 6х40 (100шт)', (SELECT category_id FROM cat_ids WHERE category_name = 'Дюбели'), 7, 70.00, 110.00, 20, true),

-- Инструменты
('RU001', 'Молоток 500г', (SELECT category_id FROM cat_ids WHERE category_name = 'Ручной инструмент'), 2, 250.00, 400.00, 5, true),
('RU002', 'Рулетка 5м', (SELECT category_id FROM cat_ids WHERE category_name = 'Ручной инструмент'), 2, 150.00, 250.00, 8, true),
('EL001', 'Перфоратор Makita HR2470', (SELECT category_id FROM cat_ids WHERE category_name = 'Электроинструмент'), 2, 4500.00, 5900.00, 2, true),
('IZ001', 'Уровень лазерный Bosch GLL 30', (SELECT category_id FROM cat_ids WHERE category_name = 'Измерительный инструмент'), 2, 2800.00, 3700.00, 2, true),

-- Лакокрасочные
('KR001', 'Краска акриловая белая (5л)', (SELECT category_id FROM cat_ids WHERE category_name = 'Краски'), 6, 380.00, 550.00, 15, true),
('EM001', 'Эмаль ПФ-115 белая (2.8кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Эмали'), 1, 240.00, 360.00, 15, true),
('LK001', 'Лак паркетный (5л)', (SELECT category_id FROM cat_ids WHERE category_name = 'Лаки'), 6, 450.00, 620.00, 10, true),
('RS001', 'Растворитель 646 (1л)', (SELECT category_id FROM cat_ids WHERE category_name = 'Растворители'), 6, 80.00, 130.00, 25, true),

-- Сантехника
('TR001', 'Труба ПНД 32мм (бухта 50м)', (SELECT category_id FROM cat_ids WHERE category_name = 'Трубы'), 3, 1800.00, 2400.00, 5, true),
('FT001', 'Фитинг ПП 25мм угол 90°', (SELECT category_id FROM cat_ids WHERE category_name = 'Фитинги'), 2, 25.00, 45.00, 50, true),
('SM001', 'Смеситель для кухни GranFest', (SELECT category_id FROM cat_ids WHERE category_name = 'Смесители'), 2, 1200.00, 1800.00, 3, true),
('ZA001', 'Кран шаровый 1/2"', (SELECT category_id FROM cat_ids WHERE category_name = 'Запорная арматура'), 2, 180.00, 280.00, 20, true),

-- Электрика
('KB001', 'Кабель ВВГ-П 3х1.5 (бухта 100м)', (SELECT category_id FROM cat_ids WHERE category_name = 'Кабель'), 3, 2200.00, 3000.00, 4, true),
('RZ001', 'Розетка Schneider Electric', (SELECT category_id FROM cat_ids WHERE category_name = 'Розетки'), 2, 180.00, 280.00, 15, true),
('VKL001', 'Выключатель одноклавишный Schneider', (SELECT category_id FROM cat_ids WHERE category_name = 'Выключатели'), 2, 150.00, 240.00, 15, true),
('AV001', 'Автомат IEK 16A', (SELECT category_id FROM cat_ids WHERE category_name = 'Автоматы'), 2, 120.00, 200.00, 10, true),

-- Отделочные
('OB001', 'Обои виниловые (10м)', (SELECT category_id FROM cat_ids WHERE category_name = 'Обои'), 3, 350.00, 520.00, 8, true),
('PL001', 'Плитка керамическая 30х30', (SELECT category_id FROM cat_ids WHERE category_name = 'Плитка'), 4, 380.00, 550.00, 20, true),
('KL001', 'Клей плиточный (25кг)', (SELECT category_id FROM cat_ids WHERE category_name = 'Клей'), 1, 180.00, 260.00, 25, true),
('GR001', 'Грунтовка глубокого проникновения (10л)', (SELECT category_id FROM cat_ids WHERE category_name = 'Грунтовка'), 6, 280.00, 400.00, 12, true)
) AS m(article, material_name, category_id, unit_id, purchase_price, selling_price, min_stock, is_active);

DROP TABLE cat_ids;


-- 6. ПОСТАВКИ (supplies)

INSERT INTO supplies (supplier_id, supply_date, invoice_number, total_amount, status) VALUES 
(1, '2024-02-01', 'INV-2024-001', 0, 'received'),
(1, '2024-02-15', 'INV-2024-015', 0, 'received'),
(2, '2024-02-05', 'SN-2024-023', 0, 'received'),
(2, '2024-02-18', 'SN-2024-045', 0, 'received'),
(3, '2024-02-10', 'IP-2024-007', 0, 'received'),
(3, '2024-02-20', 'IP-2024-012', 0, 'received'),
(4, '2024-02-12', 'TS-2024-008', 0, 'received'),
(5, '2024-02-08', 'MC-2024-032', 0, 'received'),
(6, '2024-02-14', 'KM-2024-018', 0, 'received'),
(7, '2024-02-16', 'ST-2024-009', 0, 'received'),
(8, '2024-02-19', 'EM-2024-021', 0, 'received'),
(1, '2024-02-22', 'INV-2024-028', 0, 'expected'),
(2, '2024-02-25', 'SN-2024-052', 0, 'expected');


-- 7. ДЕТАЛИ ПОСТАВОК (supply_items)

-- Создаем временную таблицу с ID материалов
CREATE TEMP TABLE mat_ids AS
SELECT material_id, article FROM materials;

-- Поставка 1 (ООО "СтройРесурс" от 01.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 1, material_id, quantity, price FROM (VALUES
('CE001', 200, 240.00),
('CE002', 150, 210.00),
('PS001', 100, 115.00),
('PS002', 80, 85.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 2 (ООО "СтройРесурс" от 15.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 2, material_id, quantity, price FROM (VALUES
('GP001', 50, 190.00),
('SHK001', 40, 270.00),
('GV001', 30, 75.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 3 (ЗАО "МастерСнаб" от 05.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 3, material_id, quantity, price FROM (VALUES
('DS001', 50, 430.00),
('DS002', 60, 300.00),
('BR001', 20, 550.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 4 (ЗАО "МастерСнаб" от 18.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 4, material_id, quantity, price FROM (VALUES
('FN001', 25, 500.00),
('VG001', 100, 170.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 5 (ИП Петров от 10.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 5, material_id, quantity, price FROM (VALUES
('SR001', 15, 140.00),
('AN001', 5, 170.00),
('BL001', 8, 240.00),
('DB001', 20, 65.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 6 (ИП Петров от 20.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 6, material_id, quantity, price FROM (VALUES
('RU001', 5, 240.00),
('RU002', 10, 140.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 7 (ООО ТехноСтрой от 12.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 7, material_id, quantity, price FROM (VALUES
('EL001', 2, 4300.00),
('IZ001', 1, 2700.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 8 (АО МеталлКом от 08.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 8, material_id, quantity, price FROM (VALUES
('KR001', 30, 360.00),
('EM001', 20, 230.00),
('LK001', 15, 430.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 9 (ООО Краски Мира от 14.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 9, material_id, quantity, price FROM (VALUES
('RS001', 40, 75.00),
('TR001', 5, 1750.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 10 (ЗАО СантехКомплект от 16.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 10, material_id, quantity, price FROM (VALUES
('FT001', 100, 22.00),
('SM001', 5, 1150.00),
('ZA001', 30, 170.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

-- Поставка 11 (ООО ЭлектроМаркет от 19.02.2024)
INSERT INTO supply_items (supply_id, material_id, quantity, price_per_unit) 
SELECT 11, material_id, quantity, price FROM (VALUES
('KB001', 4, 2100.00),
('RZ001', 20, 170.00),
('VKL001', 20, 140.00),
('AV001', 15, 115.00)
) AS s(article, quantity, price)
JOIN mat_ids m ON m.article = s.article;

DROP TABLE mat_ids;


-- 8. ТЕКУЩИЕ ОСТАТКИ (stock_balance)

-- Создаем временные таблицы
CREATE TEMP TABLE mat_ids AS SELECT material_id, article FROM materials;
CREATE TEMP TABLE cell_ids AS SELECT cell_id, cell_code FROM storage_cells;

INSERT INTO stock_balance (material_id, cell_id, quantity, last_updated) 
SELECT m.material_id, c.cell_id, quantity, CURRENT_TIMESTAMP FROM (VALUES
-- Ячейка A-01 (цемент)
('CE001', 'A-01', 135),
('CE002', 'A-01', 140),

-- Ячейка A-02 (песок)
('PS001', 'A-02', 60),
('PS002', 'A-02', 70),

-- Ячейка A-03 (гипс, штукатурка)
('GP001', 'A-03', 50),
('SHK001', 'A-03', 31),

-- Ячейка A-04 (щебень)
('SH001', 'A-04', 72),

-- Ячейка B-01 (доска)
('DS001', 'B-01', 35),

-- Ячейка B-02 (доска)
('DS002', 'B-02', 37),

-- Ячейка B-03 (брус, фанера)
('BR001', 'B-03', 17),
('FN001', 'B-03', 22),

-- Ячейка B-04 (вагонка)
('VG001', 'B-04', 80),

-- Ячейка C-01 (крепеж)
('GV001', 'C-01', 25),
('SR001', 'C-01', 13),
('AN001', 'C-01', 5),
('BL001', 'C-01', 8),

-- Ячейка C-02 (крепеж)
('DB001', 'C-02', 20),
('FT001', 'C-02', 70),

-- Ячейка C-03 (сантехника)
('ZA001', 'C-03', 25),
('SM001', 'C-03', 4),

-- Ячейка C-04 (электрика)
('RZ001', 'C-04', 15),
('VKL001', 'C-04', 18),
('AV001', 'C-04', 10),

-- Ячейка C-05 (кабель)
('KB001', 'C-05', 310),  -- в метрах

-- Ячейка D-01 (инструмент)
('RU001', 'D-01', 5),
('RU002', 'D-01', 10),
('EL001', 'D-01', 2),
('IZ001', 'D-01', 1),

-- Ячейка E-01 (лакокрасочные)
('KR001', 'E-01', 25),
('EM001', 'E-01', 18),
('LK001', 'E-01', 14),

-- Ячейка E-02 (растворители)
('RS001', 'E-02', 37),

-- Ячейка E-03 (грунтовка)
('GR001', 'E-03', 12),

-- Ячейка F-01 (крупногабарит)
('TR001', 'F-01', 5)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code
ON CONFLICT (material_id, cell_id) DO UPDATE SET
    quantity = EXCLUDED.quantity,
    last_updated = CURRENT_TIMESTAMP;

DROP TABLE mat_ids;
DROP TABLE cell_ids;


-- 9. ОТПУСК МАТЕРИАЛОВ (issues)

INSERT INTO issues (issue_date, employee, department, document_number) VALUES 
('2024-02-02', 'Петров А.А.', 'Строительная бригада №1', 'REQ-2024-001'),
('2024-02-03', 'Сидоров В.В.', 'Строительная бригада №2', 'REQ-2024-002'),
('2024-02-05', 'Иванов И.И.', 'Отдел отделки', 'REQ-2024-003'),
('2024-02-07', 'Козлов П.П.', 'Строительная бригада №1', 'REQ-2024-004'),
('2024-02-08', 'Николаев С.С.', 'Сантехнический участок', 'REQ-2024-005'),
('2024-02-10', 'Федоров Д.Д.', 'Электрики', 'REQ-2024-006'),
('2024-02-12', 'Васильев А.А.', 'Бетонный узел', 'REQ-2024-007'),
('2024-02-15', 'Григорьев В.В.', 'Плотники', 'REQ-2024-008'),
('2024-02-17', 'Алексеев И.И.', 'Маляры', 'REQ-2024-009'),
('2024-02-19', 'Дмитриев С.С.', 'Строительная бригада №3', 'REQ-2024-010'),
('2024-02-20', 'Павлов П.П.', 'Сантехнический участок', 'REQ-2024-011'),
('2024-02-21', 'Степанов А.А.', 'Электрики', 'REQ-2024-012');


-- 10. ДЕТАЛИ ОТПУСКА (issue_items)

-- Создаем временные таблицы
CREATE TEMP TABLE mat_ids AS SELECT material_id, article FROM materials;
CREATE TEMP TABLE cell_ids AS SELECT cell_id, cell_code FROM storage_cells;

-- Выдача 1 (02.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 1, m.material_id, c.cell_id, quantity FROM (VALUES
('CE001', 'A-01', 20),
('PS001', 'A-02', 15),
('DS001', 'B-01', 10)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 2 (03.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 2, m.material_id, c.cell_id, quantity FROM (VALUES
('CE001', 'A-01', 15),
('PS002', 'A-02', 10),
('DS002', 'B-02', 15)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 3 (05.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 3, m.material_id, c.cell_id, quantity FROM (VALUES
('SHK001', 'A-03', 5),
('KR001', 'E-01', 2),
('RZ001', 'C-04', 2),
('VKL001', 'C-04', 2)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 4 (07.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 4, m.material_id, c.cell_id, quantity FROM (VALUES
('SH001', 'A-04', 8),
('BR001', 'B-03', 3),
('GV001', 'C-01', 5)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 5 (08.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 5, m.material_id, c.cell_id, quantity FROM (VALUES
('FT001', 'C-02', 30),
('ZA001', 'C-03', 5)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 6 (10.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 6, m.material_id, c.cell_id, quantity FROM (VALUES
('KB001', 'C-05', 50),
('AV001', 'C-03', 5)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 7 (12.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 7, m.material_id, c.cell_id, quantity FROM (VALUES
('CE001', 'A-01', 30),
('PS001', 'A-02', 25),
('SH001', 'A-04', 20)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 8 (15.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 8, m.material_id, c.cell_id, quantity FROM (VALUES
('DS001', 'B-01', 5),
('DS002', 'B-02', 8),
('FN001', 'B-03', 3),
('SR001', 'C-01', 2)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 9 (17.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 9, m.material_id, c.cell_id, quantity FROM (VALUES
('KR001', 'E-01', 3),
('EM001', 'E-01', 2),
('LK001', 'E-01', 1),
('RS001', 'E-02', 3)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 10 (19.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 10, m.material_id, c.cell_id, quantity FROM (VALUES
('CE002', 'A-01', 10),
('SHK001', 'A-03', 4),
('VG001', 'B-04', 20)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 11 (20.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 11, m.material_id, c.cell_id, quantity FROM (VALUES
('TR001', 'F-01', 30),  -- Труба ПНД из F-01
('SM001', 'C-03', 1)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

-- Выдача 12 (21.02.2024)
INSERT INTO issue_items (issue_id, material_id, cell_id, quantity) 
SELECT 12, m.material_id, c.cell_id, quantity FROM (VALUES
('KB001', 'C-05', 40),
('RZ001', 'C-04', 3)
) AS s(article, cell_code, quantity)
JOIN mat_ids m ON m.article = s.article
JOIN cell_ids c ON c.cell_code = s.cell_code;

DROP TABLE mat_ids;
DROP TABLE cell_ids;


-- ПРОВЕРКА ЗАПОЛНЕНИЯ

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
