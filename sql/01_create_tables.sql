-- 1. ЕДИНИЦЫ ИЗМЕРЕНИЯ
CREATE TABLE units (
    unit_id SERIAL PRIMARY KEY,
    unit_name VARCHAR(20) NOT NULL UNIQUE,
    unit_short VARCHAR(5) NOT NULL
);

-- 2. КАТЕГОРИИ МАТЕРИАЛОВ
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    parent_category_id INTEGER REFERENCES categories(category_id) ON DELETE SET NULL
);

-- 3. ПОСТАВЩИКИ
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    inn VARCHAR(12) UNIQUE,
    rating INTEGER DEFAULT 3 CHECK (rating BETWEEN 1 AND 5)
);

-- 4. СКЛАДСКИЕ ЯЧЕЙКИ
CREATE TABLE storage_cells (
    cell_id SERIAL PRIMARY KEY,
    cell_code VARCHAR(20) NOT NULL UNIQUE,
    warehouse_section VARCHAR(10) NOT NULL,
    max_capacity DECIMAL(10,3),
    current_load DECIMAL(10,3) DEFAULT 0 CHECK (current_load <= max_capacity OR max_capacity IS NULL)
);

-- 5. МАТЕРИАЛЫ
CREATE TABLE materials (
    material_id SERIAL PRIMARY KEY,
    article VARCHAR(20) NOT NULL UNIQUE,
    material_name VARCHAR(200) NOT NULL,
    category_id INTEGER REFERENCES categories(category_id) ON DELETE SET NULL,
    unit_id INTEGER NOT NULL REFERENCES units(unit_id) ON DELETE RESTRICT,
    purchase_price DECIMAL(10,2),
    selling_price DECIMAL(10,2),
    min_stock DECIMAL(10,3) DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    CHECK (selling_price IS NULL OR purchase_price IS NULL OR selling_price >= purchase_price * 0.7)
);

-- 6. ПОСТАВКИ
CREATE TABLE supplies (
    supply_id SERIAL PRIMARY KEY,
    supplier_id INTEGER NOT NULL REFERENCES suppliers(supplier_id) ON DELETE CASCADE,
    supply_date DATE NOT NULL DEFAULT CURRENT_DATE,
    invoice_number VARCHAR(30) NOT NULL,
    total_amount DECIMAL(12,2) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'received' CHECK (status IN ('expected', 'received', 'cancelled'))
);

-- 7. ДЕТАЛИ ПОСТАВОК
CREATE TABLE supply_items (
    supply_item_id SERIAL PRIMARY KEY,
    supply_id INTEGER NOT NULL REFERENCES supplies(supply_id) ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES materials(material_id) ON DELETE RESTRICT,
    quantity DECIMAL(10,3) NOT NULL CHECK (quantity > 0),
    price_per_unit DECIMAL(10,2) NOT NULL CHECK (price_per_unit > 0)
);

-- 8. ОТПУСК МАТЕРИАЛОВ
CREATE TABLE issues (
    issue_id SERIAL PRIMARY KEY,
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    employee VARCHAR(100) NOT NULL,
    department VARCHAR(100),
    document_number VARCHAR(30)
);

-- 9. ДЕТАЛИ ОТПУСКА
CREATE TABLE issue_items (
    issue_item_id SERIAL PRIMARY KEY,
    issue_id INTEGER NOT NULL REFERENCES issues(issue_id) ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES materials(material_id) ON DELETE RESTRICT,
    cell_id INTEGER REFERENCES storage_cells(cell_id) ON DELETE SET NULL,
    quantity DECIMAL(10,3) NOT NULL CHECK (quantity > 0)
);

-- 10. ТЕКУЩИЕ ОСТАТКИ
CREATE TABLE stock_balance (
    balance_id SERIAL PRIMARY KEY,
    material_id INTEGER NOT NULL REFERENCES materials(material_id) ON DELETE CASCADE,
    cell_id INTEGER NOT NULL REFERENCES storage_cells(cell_id) ON DELETE CASCADE,
    quantity DECIMAL(10,3) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (material_id, cell_id)
);

-- ИНДЕКСЫ
CREATE INDEX idx_materials_article ON materials(article);
CREATE INDEX idx_materials_category ON materials(category_id);
CREATE INDEX idx_supplies_date ON supplies(supply_date);
CREATE INDEX idx_issue_items_material ON issue_items(material_id, issue_id);
CREATE INDEX idx_stock_balance_material ON stock_balance(material_id);
CREATE INDEX idx_stock_balance_cell ON stock_balance(cell_id);