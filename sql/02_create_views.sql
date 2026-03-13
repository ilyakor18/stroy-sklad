-- 1. Представление: активные материалы (по одной таблице)
CREATE OR REPLACE VIEW view_active_materials AS
SELECT 
    material_id,
    article,
    material_name,
    purchase_price,
    selling_price,
    min_stock
FROM materials
WHERE is_active = TRUE;

-- 2. Представление: детальная информация об остатках (по нескольким таблицам)
CREATE OR REPLACE VIEW view_stock_details AS
SELECT 
    m.article,
    m.material_name,
    u.unit_short,
    sb.quantity,
    sc.cell_code,
    sc.warehouse_section,
    CASE 
        WHEN sb.quantity = 0 THEN 'Отсутствует'
        WHEN sb.quantity < m.min_stock THEN 'Мало'
        ELSE 'Норма'
    END AS stock_status,
    sb.last_updated
FROM stock_balance sb
JOIN materials m ON sb.material_id = m.material_id
JOIN units u ON m.unit_id = u.unit_id
JOIN storage_cells sc ON sb.cell_id = sc.cell_id
WHERE sb.quantity > 0;

-- 3. Представление: статистика по поставщикам (с GROUP BY и HAVING)
CREATE OR REPLACE VIEW view_supplier_stats AS
SELECT 
    s.supplier_id,
    s.supplier_name,
    COUNT(DISTINCT sup.supply_id) as total_supplies,
    COUNT(DISTINCT si.material_id) as unique_materials,
    SUM(si.quantity) as total_quantity,
    AVG(si.price_per_unit) as avg_price,
    MAX(sup.supply_date) as last_supply_date
FROM suppliers s
LEFT JOIN supplies sup ON s.supplier_id = sup.supplier_id
LEFT JOIN supply_items si ON sup.supply_id = si.supply_id
GROUP BY s.supplier_id, s.supplier_name
HAVING COUNT(DISTINCT sup.supply_id) > 0;