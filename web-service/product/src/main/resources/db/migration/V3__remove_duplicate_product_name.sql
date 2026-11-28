DO $$
DECLARE
    has_name BOOLEAN;
    has_product_name BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'products'
          AND column_name = 'name'
    ) INTO has_name;

    SELECT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'products'
          AND column_name = 'product_name'
    ) INTO has_product_name;

    IF has_product_name AND has_name THEN
        UPDATE products SET name = product_name WHERE product_name IS NOT NULL;
        ALTER TABLE products DROP COLUMN product_name;
    ELSIF has_product_name THEN
        ALTER TABLE products RENAME COLUMN product_name TO name;
    END IF;
END $$;
