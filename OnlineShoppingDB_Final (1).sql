USE master;
GO

IF DB_ID('OnlineShoppingDB') IS NOT NULL
BEGIN
    ALTER DATABASE OnlineShoppingDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE OnlineShoppingDB;
END
GO

CREATE DATABASE OnlineShoppingDB;
GO

USE OnlineShoppingDB;
GO

CREATE TABLE Customers (
    CustomerID  INT IDENTITY(1,1) NOT NULL,
    FirstName   NVARCHAR(50)  NOT NULL,
    LastName    NVARCHAR(50)  NOT NULL,
    Email       NVARCHAR(100) NOT NULL,
    [Password]  NVARCHAR(255) NOT NULL,
    Phone       VARCHAR(20)   NULL,
    CreatedAt   DATETIME      NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Customers       PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email)
);

CREATE TABLE Categories (
    CategoryID   INT IDENTITY(1,1) NOT NULL,
    CategoryName NVARCHAR(100) NOT NULL,
    Description  NVARCHAR(255) NULL,
    CONSTRAINT PK_Categories      PRIMARY KEY (CategoryID),
    CONSTRAINT UQ_Categories_Name UNIQUE (CategoryName)
);

CREATE TABLE Products (
    ProductID     INT IDENTITY(1,1) NOT NULL,
    ProductName   NVARCHAR(150) NOT NULL,
    Description   NVARCHAR(MAX) NULL,
    Price         DECIMAL(10,2) NOT NULL,
    StockQuantity INT           NOT NULL,
    CategoryID    INT           NULL,
    IsAvailable   BIT           NOT NULL DEFAULT 1,
    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories (CategoryID) ON DELETE SET NULL,
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock CHECK (StockQuantity >= 0)
);

CREATE TABLE Addresses (
    AddressID      INT IDENTITY(1,1) NOT NULL,
    CustomerID     INT           NOT NULL,
    City           NVARCHAR(50)  NOT NULL,
    Street         NVARCHAR(150) NOT NULL,
    BuildingNumber NVARCHAR(20)  NULL,
    PostalCode     VARCHAR(15)   NULL,
    CONSTRAINT PK_Addresses PRIMARY KEY (AddressID),
    CONSTRAINT FK_Addresses_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID) ON DELETE CASCADE
);

CREATE TABLE ShoppingCarts (
    CartID     INT IDENTITY(1,1) NOT NULL,
    CustomerID INT         NOT NULL,
    CreatedAt  DATETIME    NOT NULL DEFAULT GETDATE(),
    CartStatus VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT PK_ShoppingCarts PRIMARY KEY (CartID),
    CONSTRAINT FK_ShoppingCarts_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID) ON DELETE CASCADE,
    CONSTRAINT CK_ShoppingCarts_Status CHECK (CartStatus IN ('Active', 'CheckedOut', 'Abandoned'))
);

CREATE TABLE CartItems (
    CartID    INT           NOT NULL,
    ProductID INT           NOT NULL,
    Quantity  INT           NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_CartItems PRIMARY KEY (CartID, ProductID),
    CONSTRAINT FK_CartItems_ShoppingCarts FOREIGN KEY (CartID)
        REFERENCES ShoppingCarts (CartID) ON DELETE CASCADE,
    CONSTRAINT FK_CartItems_Products FOREIGN KEY (ProductID)
        REFERENCES Products (ProductID),
    CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_CartItems_Price    CHECK (UnitPrice >= 0)
);

CREATE TABLE Orders (
    OrderID     INT IDENTITY(1,1) NOT NULL,
    CustomerID  INT           NOT NULL,
    AddressID   INT           NOT NULL,
    OrderDate   DATETIME      NOT NULL DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2) NOT NULL,
    OrderStatus VARCHAR(30)   NOT NULL DEFAULT 'Pending',
    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES Customers (CustomerID),
    CONSTRAINT FK_Orders_Addresses FOREIGN KEY (AddressID)  REFERENCES Addresses (AddressID),
    CONSTRAINT CK_Orders_Total  CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Status CHECK (OrderStatus IN ('Pending', 'Paid', 'Shipped', 'Delivered', 'Cancelled'))
);

CREATE TABLE OrderItems (
    OrderID     INT           NOT NULL,
    ProductID   INT           NOT NULL,
    Quantity    INT           NOT NULL,
    UnitPrice   DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderID, ProductID),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID)
        REFERENCES Orders (OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductID)
        REFERENCES Products (ProductID),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_Price    CHECK (UnitPrice >= 0)
);

CREATE TABLE Payments (
    PaymentID     INT IDENTITY(1,1) NOT NULL,
    OrderID       INT           NOT NULL,
    PaymentDate   DATETIME      NOT NULL DEFAULT GETDATE(),
    Amount        DECIMAL(10,2) NOT NULL,
    PaymentMethod VARCHAR(30)   NOT NULL,
    PaymentStatus VARCHAR(20)   NOT NULL,
    CONSTRAINT PK_Payments PRIMARY KEY (PaymentID),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) REFERENCES Orders (OrderID),
    CONSTRAINT CK_Payments_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN ('Credit Card', 'PayPal', 'Bank Transfer', 'Cash on Delivery')),
    CONSTRAINT CK_Payments_Status CHECK (PaymentStatus IN ('Pending', 'Completed', 'Failed', 'Refunded'))
);

CREATE TABLE Shipments (
    ShipmentID     INT IDENTITY(1,1) NOT NULL,
    OrderID        INT         NOT NULL,
    TrackingNumber VARCHAR(50) NULL,
    ShippingDate   DATE        NULL,
    DeliveryDate   DATE        NULL,
    ShipmentStatus VARCHAR(30) NOT NULL,
    CONSTRAINT PK_Shipments PRIMARY KEY (ShipmentID),
    CONSTRAINT FK_Shipments_Orders FOREIGN KEY (OrderID) REFERENCES Orders (OrderID),
    CONSTRAINT UQ_Shipments_Order    UNIQUE (OrderID),
    CONSTRAINT UQ_Shipments_Tracking UNIQUE (TrackingNumber),
    CONSTRAINT CK_Shipments_Status CHECK (ShipmentStatus IN ('Preparing', 'Shipped', 'In Transit', 'Delivered', 'Returned'))
);

CREATE TABLE Reviews (
    ReviewID   INT IDENTITY(1,1) NOT NULL,
    CustomerID INT           NOT NULL,
    ProductID  INT           NOT NULL,
    Rating     INT           NOT NULL,
    [Comment]  NVARCHAR(500) NULL,
    ReviewDate DATETIME      NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_Reviews PRIMARY KEY (ReviewID),
    CONSTRAINT FK_Reviews_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_Reviews_Products FOREIGN KEY (ProductID)
        REFERENCES Products (ProductID),
    CONSTRAINT UQ_Reviews_Customer_Product UNIQUE (CustomerID, ProductID),
    CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO
GO

SET IDENTITY_INSERT Customers ON;
INSERT INTO Customers (CustomerID, FirstName, LastName, Email, [Password], Phone)
VALUES
       (1, N'Ahmed', N'Hassan', N'ahmed.hassan@example.com', N'hash_ahmed_x91', N'01012345678'),
       (2, N'Sara', N'Ali', N'sara.ali@example.com', N'hash_sara_k22', N'01123456789'),
       (3, N'Omar', N'Khaled', N'omar.khaled@example.com', N'hash_omar_p73', N'01234567890'),
       (4, N'Mona', N'Adel', N'mona.adel@example.com', N'hash_mona_t55', NULL),
       (5, N'Youssef', N'Samir', N'youssef.samir@example.com', N'hash_youssef_w08', N'01555555555'),
       (6, N'Nour', N'Ibrahim', N'nour.ibrahim@example.com', N'hash_nour_a11', N'01098765432'),
       (7, N'Salma', N'Mostafa', N'salma.mostafa@example.com', N'hash_salma_b42', N'01187654321'),
       (8, N'Karim', N'Fathy', N'karim.fathy@example.com', N'hash_karim_c83', N'01276543210'),
       (9, N'Hana', N'Tarek', N'hana.tarek@example.com', N'hash_hana_d54', N'01011112222'),
       (10, N'Mahmoud', N'Ezzat', N'mahmoud.ezzat@example.com', N'hash_mahmoud_e25', NULL),
       (11, N'Aya', N'Gamal', N'aya.gamal@example.com', N'hash_aya_f76', N'01122223333'),
       (12, N'Tamer', N'Nabil', N'tamer.nabil@example.com', N'hash_tamer_g37', N'01233334444'),
       (13, N'Rania', N'Hosny', N'rania.hosny@example.com', N'hash_rania_h98', N'01044445555'),
       (14, N'Ziad', N'Ashraf', N'ziad.ashraf@example.com', N'hash_ziad_i69', N'01155556666'),
       (15, N'Farida', N'Osman', N'farida.osman@example.com', N'hash_farida_j20', N'01266667777'),
       (16, N'Hossam', N'Adel', N'hossam.adel@example.com', N'hash_hossam_k51', N'01077778888'),
       (17, N'Menna', N'Sherif', N'menna.sherif@example.com', N'hash_menna_l82', N'01188889999'),
       (18, N'Ali', N'Ragab', N'ali.ragab@example.com', N'hash_ali_m13', N'01299990000'),
       (19, N'Doaa', N'Sameh', N'doaa.sameh@example.com', N'hash_doaa_n44', N'01012340001'),
       (20, N'Yara', N'Emad', N'yara.emad@example.com', N'hash_yara_o75', N'01123450002');
SET IDENTITY_INSERT Customers OFF;
GO

SET IDENTITY_INSERT Categories ON;
INSERT INTO Categories (CategoryID, CategoryName, Description)
VALUES
       (1, N'Electronics', N'Phones, accessories and gadgets'),
       (2, N'Books', N'Educational and general books'),
       (3, N'Clothing', N'Men and women clothing'),
       (4, N'Home & Kitchen', N'Appliances and kitchen tools'),
       (5, N'Sports', N'Football, gym and outdoor equipment'),
       (6, N'Toys', N'Children toys and building sets'),
       (7, N'Beauty', N'Skin care and personal care'),
       (8, N'Health', N'Vitamins and medical supplies'),
       (9, N'Automotive', N'Car accessories and tools'),
       (10, N'Garden', N'Garden tools and watering'),
       (11, N'Office Supplies', N'Notebooks, pens and paper'),
       (12, N'Mobile Accessories', N'Cases, cables and holders'),
       (13, N'Shoes', N'Sport and casual shoes'),
       (14, N'Bags', N'Backpacks and hand bags'),
       (15, N'Kitchen Appliances', N'Small kitchen machines'),
       (16, N'Bedding', N'Sheets, pillows and blankets'),
       (17, N'Tools', N'Hand tools and power tools'),
       (18, N'Pet Supplies', N'Food and accessories for pets'),
       (19, N'Music', N'Instruments and audio'),
       (20, N'Gaming', N'Consoles and gaming accessories');
SET IDENTITY_INSERT Categories OFF;
GO

SET IDENTITY_INSERT Products ON;
INSERT INTO Products (ProductID, ProductName, Description, Price, StockQuantity, CategoryID, IsAvailable)
VALUES
       (1, N'Wireless Mouse', N'Ergonomic 2.4GHz wireless mouse', 350.00, 100, 1, 1),
       (2, N'Bluetooth Headphones', N'Over-ear headphones, 30h battery', 1200.00, 40, 1, 1),
       (3, N'USB-C Charger 65W', N'Fast charger for laptops and phones', 650.00, 75, 1, 1),
       (4, N'SQL Server Fundamentals', N'Beginner-friendly database book', 480.00, 60, 2, 1),
       (5, N'Cotton T-Shirt', N'100% cotton, many colors', 220.00, 200, 3, 1),
       (6, N'Denim Jacket', N'Classic blue denim jacket', 950.00, 30, 3, 1),
       (7, N'Coffee Maker', N'Automatic drip coffee maker', 1800.00, 20, 4, 1),
       (8, N'Non-stick Pan Set', N'3-piece non-stick pan set', 1100.00, 0, 4, 0),
       (9, N'Football', N'Size 5 training football', 300.00, 80, 5, 1),
       (10, N'Yoga Mat', N'Non-slip mat, 6 mm thick', 250.00, 65, 5, 1),
       (11, N'Building Blocks Set', N'350 pieces building set for kids', 900.00, 25, 6, 1),
       (12, N'Face Moisturizer', N'Daily moisturizer 100 ml', 180.00, 120, 7, 1),
       (13, N'Vitamin C Tablets', N'60 tablets, 500 mg', 120.00, 150, 8, 1),
       (14, N'Car Phone Holder', N'Magnetic dashboard holder', 150.00, 90, 9, 1),
       (15, N'Garden Hose 15m', N'Flexible hose with spray nozzle', 400.00, 35, 10, 1),
       (16, N'Notebook A5', N'200 pages, lined paper', 60.00, 300, 11, 1),
       (17, N'Phone Case', N'Silicone case for 6.5 inch phones', 130.00, 140, 12, 1),
       (18, N'Running Shoes', N'Light running shoes, sizes 40-45', 1400.00, 18, 13, 1),
       (19, N'Laptop Backpack', N'Water resistant, fits 15.6 inch laptop', 750.00, 40, 14, 1),
       (20, N'Drill Machine', N'Electric drill 500W with bits set', 2100.00, 10, 17, 1);
SET IDENTITY_INSERT Products OFF;
GO

SET IDENTITY_INSERT Addresses ON;
INSERT INTO Addresses (AddressID, CustomerID, City, Street, BuildingNumber, PostalCode)
VALUES
       (1, 1, N'Luxor', N'Karnak Street', N'12', N'85511'),
       (2, 2, N'Luxor', N'Al Mahatta Street', N'30', N'85511'),
       (3, 3, N'Aswan', N'Corniche El Nile', N'8', N'81511'),
       (4, 4, N'Alexandria', N'Saad Zaghloul Street', N'21', N'21500'),
       (5, 5, N'Luxor', N'Television Street', N'3', NULL),
       (6, 6, N'Luxor', N'El Karnak Road', N'18', N'85511'),
       (7, 7, N'Cairo', N'Nasr Street', N'44', N'11511'),
       (8, 8, N'Luxor', N'El Mansheya Street', N'7', N'85511'),
       (9, 9, N'Aswan', N'El Sadat Road', N'12', N'81511'),
       (10, 10, N'Qena', N'El Geish Street', N'25', N'83511'),
       (11, 11, N'Luxor', N'El Boghdady Street', N'9', N'85511'),
       (12, 12, N'Alexandria', N'El Horreya Road', N'60', N'21500'),
       (13, 13, N'Cairo', N'El Haram Street', N'101', N'12555'),
       (14, 14, N'Sohag', N'El Gomhoreya Street', N'33', N'82511'),
       (15, 15, N'Luxor', N'El Awameya Street', N'5', N'85511'),
       (16, 16, N'Aswan', N'El Corniche Street', N'14', N'81511'),
       (17, 17, N'Qena', N'El Nasr Street', N'2', N'83511'),
       (18, 18, N'Cairo', N'El Mohandesin Street', N'77', N'12411'),
       (19, 19, N'Luxor', N'El Zohour Street', N'21', N'85511'),
       (20, 20, N'Alexandria', N'El Geish Road', N'88', N'21611'),
       (21, 1, N'Cairo', N'Tahrir Street', N'5', N'11511');
SET IDENTITY_INSERT Addresses OFF;
GO

SET IDENTITY_INSERT ShoppingCarts ON;
INSERT INTO ShoppingCarts (CartID, CustomerID, CreatedAt, CartStatus)
VALUES
       (1, 1, '2026-09-28', N'CheckedOut'),
       (2, 2, '2026-10-05', N'Active'),
       (3, 3, '2026-10-11', N'Active'),
       (4, 4, '2026-10-18', N'Active'),
       (5, 5, '2026-10-24', N'Active'),
       (6, 6, '2026-10-26', N'CheckedOut'),
       (7, 7, '2026-10-30', N'Active'),
       (8, 8, '2026-11-03', N'Active'),
       (9, 9, '2026-11-07', N'Abandoned'),
       (10, 10, '2026-11-10', N'Active'),
       (11, 11, '2026-11-14', N'CheckedOut'),
       (12, 12, '2026-11-18', N'Active'),
       (13, 13, '2026-11-22', N'Active'),
       (14, 14, '2026-11-25', N'Active'),
       (15, 15, '2026-11-29', N'Abandoned'),
       (16, 16, '2026-12-02', N'Active'),
       (17, 17, '2026-12-05', N'CheckedOut'),
       (18, 18, '2026-12-08', N'Active'),
       (19, 19, '2026-12-11', N'Active'),
       (20, 20, '2026-12-14', N'Active');
SET IDENTITY_INSERT ShoppingCarts OFF;
GO

SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderID, CustomerID, AddressID, OrderDate, TotalAmount, OrderStatus)
VALUES
       (1, 1, 1, '2026-10-02', 1900.00, N'Delivered'),
       (2, 2, 2, '2026-10-10', 920.00, N'Shipped'),
       (3, 3, 3, '2026-10-15', 1800.00, N'Paid'),
       (4, 4, 4, '2026-10-20', 1600.00, N'Pending'),
       (5, 5, 5, '2026-10-25', 420.00, N'Delivered'),
       (6, 6, 6, '2026-10-28', 250.00, N'Delivered'),
       (7, 7, 7, '2026-11-01', 1030.00, N'Shipped'),
       (8, 8, 8, '2026-11-05', 360.00, N'Delivered'),
       (9, 9, 9, '2026-11-09', 360.00, N'Paid'),
       (10, 10, 10, '2026-11-12', 1400.00, N'Shipped'),
       (11, 11, 11, '2026-11-16', 900.00, N'Delivered'),
       (12, 12, 12, '2026-11-20', 2100.00, N'Paid'),
       (13, 13, 13, '2026-11-24', 400.00, N'Pending'),
       (14, 14, 14, '2026-11-27', 350.00, N'Delivered'),
       (15, 15, 15, '2026-12-01', 1850.00, N'Delivered'),
       (16, 16, 16, '2026-12-04', 960.00, N'Shipped'),
       (17, 17, 17, '2026-12-07', 660.00, N'Paid'),
       (18, 18, 18, '2026-12-10', 950.00, N'Delivered'),
       (19, 19, 19, '2026-12-13', 1800.00, N'Cancelled'),
       (20, 20, 20, '2026-12-16', 1100.00, N'Delivered');
SET IDENTITY_INSERT Orders OFF;
GO

INSERT INTO CartItems (CartID, ProductID, Quantity, UnitPrice)
VALUES
       (1, 2, 1, 1200.00),
       (1, 5, 3, 220.00),
       (2, 6, 1, 950.00),
       (3, 1, 2, 350.00),
       (4, 10, 1, 250.00),
       (4, 16, 2, 60.00),
       (5, 11, 1, 900.00),
       (6, 12, 1, 180.00),
       (7, 13, 3, 120.00),
       (8, 18, 1, 1400.00),
       (9, 19, 1, 750.00),
       (10, 20, 1, 2100.00),
       (11, 15, 1, 400.00),
       (12, 9, 2, 300.00),
       (13, 17, 1, 130.00),
       (14, 14, 1, 150.00),
       (15, 16, 5, 60.00),
       (16, 12, 2, 180.00),
       (17, 10, 1, 250.00),
       (18, 19, 1, 750.00),
       (19, 3, 1, 650.00),
       (20, 4, 1, 480.00);
GO

INSERT INTO OrderItems (OrderID, ProductID, Quantity, UnitPrice)
VALUES
       (1, 1, 2, 350.00),
       (1, 2, 1, 1200.00),
       (2, 4, 1, 480.00),
       (2, 5, 2, 220.00),
       (3, 7, 1, 1800.00),
       (4, 6, 1, 950.00),
       (4, 3, 1, 650.00),
       (5, 9, 1, 300.00),
       (5, 16, 2, 60.00),
       (6, 10, 1, 250.00),
       (7, 11, 1, 900.00),
       (7, 17, 1, 130.00),
       (8, 12, 2, 180.00),
       (9, 13, 3, 120.00),
       (10, 18, 1, 1400.00),
       (11, 19, 1, 750.00),
       (11, 14, 1, 150.00),
       (12, 20, 1, 2100.00),
       (13, 15, 1, 400.00),
       (14, 1, 1, 350.00),
       (15, 2, 1, 1200.00),
       (15, 3, 1, 650.00),
       (16, 4, 2, 480.00),
       (17, 5, 3, 220.00),
       (18, 6, 1, 950.00),
       (19, 7, 1, 1800.00),
       (20, 8, 1, 1100.00);
GO

SET IDENTITY_INSERT Payments ON;
INSERT INTO Payments (PaymentID, OrderID, PaymentDate, Amount, PaymentMethod, PaymentStatus)
VALUES
       (1, 1, '2026-10-02', 1900.00, N'Credit Card', N'Completed'),
       (2, 2, '2026-10-10', 920.00, N'PayPal', N'Completed'),
       (3, 3, '2026-10-15', 1800.00, N'Bank Transfer', N'Completed'),
       (4, 4, '2026-10-20', 1600.00, N'Cash on Delivery', N'Pending'),
       (5, 5, '2026-10-25', 420.00, N'Cash on Delivery', N'Completed'),
       (6, 6, '2026-10-28', 250.00, N'Credit Card', N'Completed'),
       (7, 7, '2026-11-01', 1030.00, N'PayPal', N'Completed'),
       (8, 8, '2026-11-05', 360.00, N'Credit Card', N'Completed'),
       (9, 9, '2026-11-09', 360.00, N'Bank Transfer', N'Completed'),
       (10, 10, '2026-11-12', 1400.00, N'Credit Card', N'Completed'),
       (11, 11, '2026-11-16', 900.00, N'PayPal', N'Completed'),
       (12, 12, '2026-11-20', 2100.00, N'Bank Transfer', N'Completed'),
       (13, 13, '2026-11-24', 400.00, N'Cash on Delivery', N'Pending'),
       (14, 14, '2026-11-27', 350.00, N'Credit Card', N'Completed'),
       (15, 15, '2026-12-01', 1850.00, N'Credit Card', N'Completed'),
       (16, 16, '2026-12-04', 960.00, N'PayPal', N'Completed'),
       (17, 17, '2026-12-07', 660.00, N'Credit Card', N'Failed'),
       (18, 18, '2026-12-10', 950.00, N'Cash on Delivery', N'Completed'),
       (19, 19, '2026-12-13', 1800.00, N'Bank Transfer', N'Refunded'),
       (20, 20, '2026-12-16', 1100.00, N'Credit Card', N'Completed');
SET IDENTITY_INSERT Payments OFF;
GO

SET IDENTITY_INSERT Shipments ON;
INSERT INTO Shipments (ShipmentID, OrderID, TrackingNumber, ShippingDate, DeliveryDate, ShipmentStatus)
VALUES
       (1, 1, N'TRK1001', '2026-10-03', '2026-10-05', N'Delivered'),
       (2, 2, N'TRK1002', '2026-10-11', NULL, N'In Transit'),
       (3, 3, NULL, NULL, NULL, N'Preparing'),
       (4, 5, N'TRK1005', '2026-10-26', '2026-10-28', N'Delivered'),
       (5, 6, N'TRK1006', '2026-10-29', '2026-10-31', N'Delivered'),
       (6, 7, N'TRK1007', '2026-11-02', NULL, N'In Transit'),
       (7, 8, N'TRK1008', '2026-11-06', '2026-11-09', N'Delivered'),
       (8, 9, N'TRK1009', '2026-11-10', NULL, N'Shipped'),
       (9, 10, N'TRK1010', '2026-11-13', NULL, N'In Transit'),
       (10, 11, N'TRK1011', '2026-11-17', '2026-11-20', N'Delivered'),
       (11, 12, N'TRK1012', '2026-11-21', '2026-11-24', N'Delivered'),
       (12, 14, N'TRK1014', '2026-11-28', '2026-12-01', N'Delivered'),
       (13, 15, N'TRK1015', '2026-12-02', '2026-12-05', N'Delivered'),
       (14, 16, N'TRK1016', '2026-12-05', NULL, N'In Transit'),
       (15, 17, N'TRK1017', '2026-12-08', NULL, N'Shipped'),
       (16, 18, N'TRK1018', '2026-12-11', '2026-12-14', N'Delivered'),
       (17, 20, N'TRK1020', '2026-12-17', '2026-12-19', N'Delivered');
SET IDENTITY_INSERT Shipments OFF;
GO

SET IDENTITY_INSERT Reviews ON;
INSERT INTO Reviews (ReviewID, CustomerID, ProductID, Rating, [Comment])
VALUES
       (1, 1, 1, 5, N'Great mouse, very comfortable.'),
       (2, 1, 2, 4, N'Good sound quality.'),
       (3, 2, 4, 5, N'Clear and helpful book.'),
       (4, 3, 7, 3, N'Works fine but a bit noisy.'),
       (5, 4, 6, 4, N'Nice jacket, good material.'),
       (6, 5, 9, 4, N'Good ball for training.'),
       (7, 6, 10, 5, N'Very comfortable mat.'),
       (8, 7, 11, 3, N'Nice set but the pieces are small.'),
       (9, 8, 12, 4, N'Good for dry skin.'),
       (10, 9, 13, 5, N'Good price for the quality.'),
       (11, 10, 18, 4, N'Light and comfortable for running.'),
       (12, 11, 19, 5, N'Strong bag, fits my laptop.'),
       (13, 12, 20, 3, N'Works well but it is loud.'),
       (14, 13, 15, 4, N'Good length for a small garden.'),
       (15, 14, 1, 4, N'Second one I buy, still good.'),
       (16, 15, 16, 5, N'Good price for the quality.'),
       (17, 16, 2, 4, N'Battery lasts all day.'),
       (18, 17, 3, 5, N'Charges my laptop quickly.'),
       (19, 18, 6, 3, N'Nice jacket but the size is small.'),
       (20, 19, 7, 4, N'Makes good coffee every morning.'),
       (21, 20, 8, 2, N'The pan set arrived with a scratch.');
SET IDENTITY_INSERT Reviews OFF;
GO

CREATE VIEW vw_CustomerInfo AS
SELECT CustomerID, FirstName, LastName, Email, Phone
FROM Customers;
GO

CREATE VIEW vw_AvailableProducts AS
SELECT ProductID, ProductName, Price, StockQuantity
FROM Products
WHERE IsAvailable = 1;
GO

SELECT * FROM vw_CustomerInfo;
SELECT * FROM vw_AvailableProducts;
GO

SELECT * FROM Customers;
SELECT * FROM Categories;
SELECT * FROM Products;
SELECT * FROM Addresses;
SELECT * FROM ShoppingCarts;
SELECT * FROM CartItems;
SELECT * FROM Orders;
SELECT * FROM OrderItems;
SELECT * FROM Payments;
SELECT * FROM Shipments;
SELECT * FROM Reviews;

SELECT ProductName, Price
FROM Products;

SELECT ProductName, Price, Price * 0.9 AS PriceAfter10PercentDiscount
FROM Products;

SELECT FirstName + ' ' + LastName AS [Full Name], Email
FROM Customers;

SELECT DISTINCT City
FROM Addresses;

SELECT ProductName, StockQuantity
FROM Products
WHERE StockQuantity < 50;

SELECT ProductName, Price
FROM Products
WHERE Price BETWEEN 300 AND 1000;

SELECT ProductName, CategoryID
FROM Products
WHERE CategoryID IN (1, 3);

SELECT ProductName
FROM Products
WHERE ProductName LIKE 'C%';

SELECT FirstName, LastName, Phone
FROM Customers
WHERE Phone IS NULL;

SELECT ShipmentID, OrderID, TrackingNumber
FROM Shipments
WHERE TrackingNumber IS NOT NULL;

SELECT ProductName, CategoryID, Price
FROM Products
WHERE (CategoryID = 1 OR CategoryID = 3) AND Price >= 500;

SELECT ProductName, CategoryID
FROM Products
WHERE NOT (CategoryID = 1 OR CategoryID = 2);

SELECT ProductName, Price
FROM Products
ORDER BY Price DESC;

SELECT ProductName, Price
FROM Products
ORDER BY CategoryID, Price DESC;

SELECT ProductName, LEN(ProductName) AS NameLength
FROM Products
ORDER BY LEN(ProductName) DESC;

SELECT OrderID, ProductID, Quantity, UnitPrice, Quantity * UnitPrice AS LineTotal
FROM OrderItems;

SELECT OrderID, TotalAmount, OrderStatus
FROM Orders
WHERE OrderStatus IN ('Pending', 'Paid', 'Shipped')
ORDER BY TotalAmount DESC;

SELECT FirstName AS Name
FROM Customers
UNION
SELECT LastName
FROM Customers;

SELECT ProductID FROM Products
EXCEPT
SELECT ProductID FROM OrderItems;

SELECT ProductID FROM OrderItems
INTERSECT
SELECT ProductID FROM CartItems;
GO

SELECT p.ProductName, c.CategoryName, p.Price
FROM Products p
INNER JOIN Categories c ON p.CategoryID = c.CategoryID;

SELECT cu.FirstName + ' ' + cu.LastName AS Customer, SUM(o.TotalAmount) AS TotalOrders
FROM Customers cu
INNER JOIN Orders o ON o.CustomerID = cu.CustomerID
GROUP BY cu.FirstName, cu.LastName;

SELECT COUNT(*) AS AllCustomers, COUNT(Phone) AS CustomersWithPhone
FROM Customers;

SELECT SUM(TotalAmount) AS AllSales, AVG(TotalAmount) AS AverageOrder
FROM Orders;

SELECT MIN(Price) AS Cheapest, MAX(Price) AS MostExpensive
FROM Products;

SELECT MIN(OrderDate) AS FirstOrder, MAX(OrderDate) AS LastOrder
FROM Orders;

SELECT MIN(ProductName) AS FirstNameAlphabetically, MAX(ProductName) AS LastNameAlphabetically
FROM Products;

SELECT CategoryID, COUNT(*) AS NumberOfProducts
FROM Products
GROUP BY CategoryID;

SELECT CategoryID, AVG(Price) AS AveragePrice, SUM(StockQuantity) AS TotalStock
FROM Products
GROUP BY CategoryID;

SELECT CategoryID, IsAvailable, COUNT(*) AS NumberOfProducts
FROM Products
GROUP BY CategoryID, IsAvailable
ORDER BY CategoryID;

SELECT c.CategoryName, COUNT(*) AS NumberOfProducts
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY NumberOfProducts DESC;

SELECT CategoryID, COUNT(*) AS NumberOfProducts
FROM Products
GROUP BY CategoryID
HAVING COUNT(*) > 1;

SELECT CustomerID, SUM(TotalAmount) AS TotalOfHisOrders
FROM Orders
GROUP BY CustomerID
HAVING SUM(TotalAmount) > 1000
ORDER BY TotalOfHisOrders DESC;

SELECT CategoryID, COUNT(*) AS NumberOfProducts
FROM Products
WHERE Price > 200
GROUP BY CategoryID
HAVING COUNT(*) >= 2;
GO

SELECT ProductName, Price
FROM Products
WHERE Price = (SELECT MAX(Price) FROM Products);

SELECT ProductName, Price
FROM Products
WHERE Price > (SELECT AVG(Price) FROM Products);

SELECT FirstName, LastName
FROM Customers
WHERE CustomerID IN (SELECT CustomerID FROM Orders);

SELECT CategoryName
FROM Categories
WHERE CategoryID IN (SELECT CategoryID FROM Products WHERE CategoryID IS NOT NULL);

SELECT ProductName, Price
FROM Products
WHERE Price > ANY (SELECT Price FROM Products WHERE CategoryID = 1);

SELECT ProductName, Price
FROM Products
WHERE Price > ALL (SELECT Price FROM Products WHERE CategoryID = 1);

SELECT p.ProductName, p.Price, p.CategoryID
FROM Products p
WHERE p.Price > (SELECT AVG(p2.Price)
                 FROM Products p2
                 WHERE p2.CategoryID = p.CategoryID);

SELECT c.CategoryName
FROM Categories c
WHERE EXISTS (SELECT 1 FROM Products p WHERE p.CategoryID = c.CategoryID);

SELECT c.CategoryName
FROM Categories c
WHERE NOT EXISTS (SELECT 1 FROM Products p WHERE p.CategoryID = c.CategoryID);

SELECT ProductName
FROM Products
WHERE ProductID NOT IN (SELECT ProductID FROM OrderItems);

SELECT CustomerID, SUM(TotalAmount) AS TotalOfHisOrders
FROM Orders
GROUP BY CustomerID
HAVING SUM(TotalAmount) > (SELECT AVG(TotalAmount) FROM Orders);
GO

CREATE VIEW vw_CategorySummary (CategoryName, NumberOfProducts, TotalStock) AS
SELECT c.CategoryName, COUNT(*), SUM(p.StockQuantity)
FROM Categories c
JOIN Products p ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName;
GO

SELECT * FROM vw_CategorySummary;

SELECT CategoryName, TotalStock
FROM vw_CategorySummary
WHERE NumberOfProducts > 1;
GO

CREATE VIEW vw_ProductPrices AS
SELECT ProductID, ProductName, Price
FROM Products;
GO

SELECT * FROM vw_ProductPrices;

SELECT t.CategoryID, t.Total
FROM (SELECT CategoryID, SUM(Price) AS Total
      FROM Products
      GROUP BY CategoryID) AS t
WHERE t.Total > 5000;
GO

SELECT 'Customers' AS TableName, COUNT(*) AS RowsCount FROM Customers
UNION ALL SELECT 'Categories',    COUNT(*) FROM Categories
UNION ALL SELECT 'Products',      COUNT(*) FROM Products
UNION ALL SELECT 'Addresses',     COUNT(*) FROM Addresses
UNION ALL SELECT 'ShoppingCarts', COUNT(*) FROM ShoppingCarts
UNION ALL SELECT 'CartItems',     COUNT(*) FROM CartItems
UNION ALL SELECT 'Orders',        COUNT(*) FROM Orders
UNION ALL SELECT 'OrderItems',    COUNT(*) FROM OrderItems
UNION ALL SELECT 'Payments',      COUNT(*) FROM Payments
UNION ALL SELECT 'Shipments',     COUNT(*) FROM Shipments
UNION ALL SELECT 'Reviews',       COUNT(*) FROM Reviews;
GO
