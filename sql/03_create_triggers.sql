-- 1. Функция для обновления остатков при поступлении материалов
CREATE OR REPLACE FUNCTION update_stock_on_supply()
RETURNS TRIGGER AS $$
DECLARE
    target_cell INTEGER;
BEGIN
    -- Выбираем первую подходящую ячейку
    SELECT cell_id INTO target_cell 
    FROM storage_cells 
    LIMIT 1;
    
    -- Проверяем, есть ли уже этот материал в ячейке
    IF EXISTS (SELECT 1 FROM stock_balance WHERE material_id = NEW.material_id AND cell_id = target_cell) THEN
        UPDATE stock_balance 
        SET quantity = quantity + NEW.quantity,
            last_updated = CURRENT_TIMESTAMP
        WHERE material_id = NEW.material_id AND cell_id = target_cell;
    ELSE
        INSERT INTO stock_balance (material_id, cell_id, quantity)
        VALUES (NEW.material_id, target_cell, NEW.quantity);
    END IF;
    
    -- Обновляем общую сумму поставки
    UPDATE supplies 
    SET total_amount = (
        SELECT SUM(quantity * price_per_unit) 
        FROM supply_items 
        WHERE supply_id = NEW.supply_id
    )
    WHERE supply_id = NEW.supply_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггер на добавление поставки
DROP TRIGGER IF EXISTS trigger_update_stock_on_supply ON supply_items;
CREATE TRIGGER trigger_update_stock_on_supply
    AFTER INSERT ON supply_items
    FOR EACH ROW
    EXECUTE FUNCTION update_stock_on_supply();

-- 2. Функция для проверки остатков при отпуске материалов
CREATE OR REPLACE FUNCTION check_stock_before_issue()
RETURNS TRIGGER AS $$
BEGIN
    -- Проверяем, достаточно ли материала
    IF NOT EXISTS (
        SELECT 1 FROM stock_balance 
        WHERE material_id = NEW.material_id 
        AND cell_id = NEW.cell_id 
        AND quantity >= NEW.quantity
    ) THEN
        RAISE EXCEPTION 'Недостаточно материала % в ячейке %', NEW.material_id, NEW.cell_id;
    END IF;
    
    -- Уменьшаем остаток
    UPDATE stock_balance 
    SET quantity = quantity - NEW.quantity,
        last_updated = CURRENT_TIMESTAMP
    WHERE material_id = NEW.material_id AND cell_id = NEW.cell_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггер на отпуск материалов
DROP TRIGGER IF EXISTS trigger_check_stock_before_issue ON issue_items;
CREATE TRIGGER trigger_check_stock_before_issue
    BEFORE INSERT ON issue_items
    FOR EACH ROW
    EXECUTE FUNCTION check_stock_before_issue();