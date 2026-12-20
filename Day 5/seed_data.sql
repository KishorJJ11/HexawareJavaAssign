USE RetailInventoryDB;

INSERT INTO Category (category_name) VALUES
('Electronics'),
('Home Appliances'),
('Furniture'),
('Groceries'),
('Clothing'),
('Footwear'),
('Stationery'),
('Sports & Fitness'),
('Beauty & Personal Care'),
('Kitchenware');

INSERT INTO Supplier (supplier_name, supplier_phone) VALUES
('Apex Distributors', '9840111222'),
('South India Traders', '9840222333'),
('Metro Wholesale Co', '9840333444'),
('Prime Supply Chain', '9840444555'),
('Kaveri Goods Pvt Ltd', '9840555666'),
('Global Tech Imports', '9840666777'),
('Chennai Retail Hub', '9840777888'),
('Vanguard Logistics', '9840888999'),
('Elite Home Supplies', '9840999000'),
('Nova Consumer Goods', '9841000111');

-- 3. Warehouse (10 rows)
INSERT INTO Warehouse (warehouse_name, location) VALUES
('Chennai Central Hub', 'Guindy, Chennai'),
('North Chennai Depot', 'Ambattur, Chennai'),
('Coimbatore West Hub', 'Peelamedu, Coimbatore'),
('Madurai South Depot', 'Mattuthavani, Madurai'),
('Trichy Transit Hub', 'Thillai Nagar, Trichy'),
('Salem Regional Store', 'Fairlands, Salem'),
('Vellore Logistics Bay', 'Katpadi, Vellore'),
('Erode Textile Depot', 'Perundurai, Erode'),
('Tirunelveli Hub', 'Palayamkottai, Tirunelveli'),
('Hosur Industrial Bay', 'SIPCOT, Hosur');

-- 4. Product (10 rows)
INSERT INTO Product (sku, product_name, category_id, supplier_id, reorder_level) VALUES
('SKU-1001', 'Wireless Mouse', 1, 6, 15),
('SKU-1002', 'Induction Cooktop', 2, 1, 10),
('SKU-1003', 'Ergonomic Office Chair', 3, 9, 5),
('SKU-1004', 'Organic Basmati Rice 5kg', 4, 5, 25),
('SKU-1005', 'Cotton Polo T-Shirt', 5, 2, 20),
('SKU-1006', 'Running Shoes Size 9', 6, 3, 12),
('SKU-1007', 'A4 Printer Paper Ream', 7, 4, 30),
('SKU-1008', 'Yoga Mat 6mm', 8, 8, 10),
('SKU-1009', 'Herbal Face Wash 150ml', 9, 10, 20),
('SKU-1010', 'Stainless Steel Pressure Cooker', 10, 7, 8);

INSERT INTO Inventory (sku, warehouse_id, quantity) VALUES
('SKU-1001', 1, 50),
('SKU-1002', 2, 20),
('SKU-1003', 3, 12),
('SKU-1004', 4, 100),
('SKU-1005', 5, 65),
('SKU-1006', 6, 30),
('SKU-1007', 7, 120),
('SKU-1008', 8, 25),
('SKU-1009', 9, 45),
('SKU-1010', 10, 18);


USE RetailInventoryDB;

-- BEFORE UPDATE
SELECT * FROM Supplier WHERE supplier_id = 1;

-- UPDATE
UPDATE Supplier
SET supplier_phone = '9840999111'
WHERE supplier_id = 1;

-- AFTER UPDATE
SELECT * FROM Supplier WHERE supplier_id = 1;



-- BEFORE DELETE
SELECT * FROM Inventory WHERE sku = 'SKU-1010';
SELECT * FROM Product WHERE sku = 'SKU-1010';

-- Child row first (because of ON DELETE RESTRICT), then Parent row
DELETE FROM Inventory WHERE sku = 'SKU-1010';
DELETE FROM Product WHERE sku = 'SKU-1010';

-- AFTER DELETE (Rendum empty result varanum)
SELECT * FROM Inventory WHERE sku = 'SKU-1010';
SELECT * FROM Product WHERE sku = 'SKU-1010';