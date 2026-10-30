/* =====================================================================
   Arok Shoe Store - Database setup script (SQL Server / LocalDB)
   ---------------------------------------------------------------------
   This script is run automatically the first time the website starts
   (see App_Code/DbInitializer.cs). It creates App_Data\ArokDB.mdf,
   builds all tables with their constraints and inserts sample data.
   It can also be run by hand in SSMS / Visual Studio against an
   empty database.
   ===================================================================== */

CREATE TABLE Users (
    UserId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Users PRIMARY KEY,
    Email         NVARCHAR(150) NOT NULL CONSTRAINT UQ_Users_Email UNIQUE,
    FullName      NVARCHAR(100) NOT NULL,
    PasswordHash  NVARCHAR(100) NOT NULL,
    Salt          NVARCHAR(50)  NOT NULL,
    Phone         NVARCHAR(20)  NULL,
    Address       NVARCHAR(255) NULL,
    Role          NVARCHAR(10)  NOT NULL CONSTRAINT DF_Users_Role DEFAULT 'Member',
    Points        INT NOT NULL CONSTRAINT DF_Users_Points DEFAULT 0,
    IsActive      BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT 1,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT GETDATE(),
    CONSTRAINT CK_Users_Role CHECK (Role IN ('Admin', 'Member')),
    CONSTRAINT CK_Users_Points CHECK (Points >= 0)
);
GO

CREATE TABLE Categories (
    CategoryId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
    CategoryName  NVARCHAR(50)  NOT NULL CONSTRAINT UQ_Categories_Name UNIQUE,
    Description   NVARCHAR(255) NULL
);
GO

CREATE TABLE Products (
    ProductId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
    CategoryId    INT NOT NULL CONSTRAINT FK_Products_Categories REFERENCES Categories(CategoryId),
    ProductName   NVARCHAR(100) NOT NULL,
    Description   NVARCHAR(1000) NULL,
    Price         DECIMAL(10,2) NOT NULL,
    Stock         INT NOT NULL,
    ImageUrl      NVARCHAR(255) NULL,
    Brand         NVARCHAR(50)  NULL,
    IsActive      BIT NOT NULL CONSTRAINT DF_Products_IsActive DEFAULT 1,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_Products_CreatedAt DEFAULT GETDATE(),
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock CHECK (Stock >= 0)
);
GO

CREATE TABLE CartItems (
    CartItemId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CartItems PRIMARY KEY,
    UserId        INT NOT NULL CONSTRAINT FK_CartItems_Users REFERENCES Users(UserId) ON DELETE CASCADE,
    ProductId     INT NOT NULL CONSTRAINT FK_CartItems_Products REFERENCES Products(ProductId) ON DELETE CASCADE,
    Size          INT NOT NULL,
    Quantity      INT NOT NULL,
    AddedAt       DATETIME NOT NULL CONSTRAINT DF_CartItems_AddedAt DEFAULT GETDATE(),
    CONSTRAINT UQ_CartItems UNIQUE (UserId, ProductId, Size),
    CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0)
);
GO

CREATE TABLE Orders (
    OrderId         INT IDENTITY(1001,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
    UserId          INT NOT NULL CONSTRAINT FK_Orders_Users REFERENCES Users(UserId),
    OrderDate       DATETIME NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT GETDATE(),
    SubTotal        DECIMAL(10,2) NOT NULL,
    Discount        DECIMAL(10,2) NOT NULL CONSTRAINT DF_Orders_Discount DEFAULT 0,
    TotalAmount     DECIMAL(10,2) NOT NULL,
    PaymentMethod   NVARCHAR(30)  NOT NULL,
    RecipientName   NVARCHAR(100) NOT NULL,
    ContactPhone    NVARCHAR(20)  NOT NULL,
    ShippingAddress NVARCHAR(255) NOT NULL,
    CouponCode      NVARCHAR(20)  NULL,
    Status          NVARCHAR(20)  NOT NULL CONSTRAINT DF_Orders_Status DEFAULT 'Pending',
    StatusUpdatedAt DATETIME NOT NULL CONSTRAINT DF_Orders_StatusUpdatedAt DEFAULT GETDATE(),
    CONSTRAINT CK_Orders_Status CHECK (Status IN ('Pending', 'Delivery', 'Delivered', 'Cancelled')),
    CONSTRAINT CK_Orders_Amounts CHECK (SubTotal >= 0 AND Discount >= 0 AND TotalAmount >= 0)
);
GO

CREATE TABLE OrderItems (
    OrderItemId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrderItems PRIMARY KEY,
    OrderId       INT NOT NULL CONSTRAINT FK_OrderItems_Orders REFERENCES Orders(OrderId) ON DELETE CASCADE,
    ProductId     INT NOT NULL CONSTRAINT FK_OrderItems_Products REFERENCES Products(ProductId),
    Size          INT NOT NULL,
    Quantity      INT NOT NULL,
    UnitPrice     DECIMAL(10,2) NOT NULL,
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0)
);
GO

CREATE TABLE Ratings (
    RatingId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Ratings PRIMARY KEY,
    UserId        INT NOT NULL CONSTRAINT FK_Ratings_Users REFERENCES Users(UserId),
    ProductId     INT NOT NULL CONSTRAINT FK_Ratings_Products REFERENCES Products(ProductId),
    OrderId       INT NOT NULL CONSTRAINT FK_Ratings_Orders REFERENCES Orders(OrderId),
    Stars         INT NOT NULL,
    Comment       NVARCHAR(500) NULL,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_Ratings_CreatedAt DEFAULT GETDATE(),
    CONSTRAINT UQ_Ratings UNIQUE (UserId, ProductId, OrderId),
    CONSTRAINT CK_Ratings_Stars CHECK (Stars BETWEEN 1 AND 5)
);
GO

CREATE TABLE Feedback (
    FeedbackId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Feedback PRIMARY KEY,
    Name          NVARCHAR(100)  NOT NULL,
    Email         NVARCHAR(150)  NOT NULL,
    Message       NVARCHAR(1000) NOT NULL,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_Feedback_CreatedAt DEFAULT GETDATE()
);
GO

CREATE TABLE Wishlist (
    WishlistId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Wishlist PRIMARY KEY,
    UserId        INT NOT NULL CONSTRAINT FK_Wishlist_Users REFERENCES Users(UserId) ON DELETE CASCADE,
    ProductId     INT NOT NULL CONSTRAINT FK_Wishlist_Products REFERENCES Products(ProductId) ON DELETE CASCADE,
    AddedAt       DATETIME NOT NULL CONSTRAINT DF_Wishlist_AddedAt DEFAULT GETDATE(),
    CONSTRAINT UQ_Wishlist UNIQUE (UserId, ProductId)
);
GO

CREATE TABLE Coupons (
    CouponId        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Coupons PRIMARY KEY,
    Code            NVARCHAR(20) NOT NULL CONSTRAINT UQ_Coupons_Code UNIQUE,
    DiscountPercent INT NOT NULL,
    ExpiryDate      DATE NOT NULL,
    IsActive        BIT NOT NULL CONSTRAINT DF_Coupons_IsActive DEFAULT 1,
    CONSTRAINT CK_Coupons_Discount CHECK (DiscountPercent BETWEEN 1 AND 90)
);
GO

/* ------------------------------------------------------------------
   Sample data
   Passwords are stored as salted SHA-256 hashes:
     admin@arok.com   / Admin@123   (Admin)
     member@arok.com  / Member@123  (Member)
     other members    / Demo@1234
   ------------------------------------------------------------------ */

INSERT INTO Users (Email, FullName, PasswordHash, Salt, Phone, Address, Role, Points, IsActive, CreatedAt) VALUES
('admin@arok.com',  'Arok Administrator', 'pPYx23Id12f65IDVYPTQvCEP5d7zdd3nAUf69uO0kRE=', 'puo87ZzE9+HCWVCcYNHTbA==', '0123456789', 'Arok HQ, Bukit Jalil, Kuala Lumpur', 'Admin', 0, 1, DATEADD(DAY, -60, GETDATE())),
('member@arok.com', 'Test Member',        'hhsLenjdL8grQe0n2Ym6y6wbsTRlmcYab3OozVR3JGo=', 'l7DHQvUv/LULTz3S9GKuXA==', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', 'Member', 102, 1, DATEADD(DAY, -30, GETDATE())),
('aina@example.com',   'Aina Rahman',     'cDuHq2JyKkajedhGBlqFd/+djC1aovshOMtGxhUlUzE=', 's8ZKrpHrP6wDhZle9JtJxw==', '0172233445', '8 Jalan Ampang, 50450 Kuala Lumpur', 'Member', 36, 1, DATEADD(DAY, -25, GETDATE())),
('daniel@example.com', 'Daniel Lee',      'cDuHq2JyKkajedhGBlqFd/+djC1aovshOMtGxhUlUzE=', 's8ZKrpHrP6wDhZle9JtJxw==', '0163344556', '21 Jalan SS2/24, 47300 Petaling Jaya', 'Member', 80, 1, DATEADD(DAY, -20, GETDATE())),
('priya@example.com',  'Priya Nair',      'cDuHq2JyKkajedhGBlqFd/+djC1aovshOMtGxhUlUzE=', 's8ZKrpHrP6wDhZle9JtJxw==', '0124455667', '5 Lorong Maarof, 59000 Bangsar', 'Member', 51, 1, DATEADD(DAY, -15, GETDATE()));
GO

INSERT INTO Categories (CategoryName, Description) VALUES
('Sneakers', 'Everyday casual sneakers for street and campus.'),
('Sports',   'Running and training shoes built for performance.'),
('Formal',   'Leather shoes for office, weddings and events.'),
('Boots',    'Durable boots for city style and outdoor trails.'),
('Kids',     'Light, comfortable shoes for growing feet.'),
('Sandals',  'Slides and sandals for warm days.');
GO

INSERT INTO Products (CategoryId, ProductName, Description, Price, Stock, ImageUrl, Brand, IsActive, CreatedAt) VALUES
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sneakers'), 'Arok Street Low', 'Our signature low-top sneaker with a cushioned insole, breathable lining and a durable rubber cupsole. Clean enough for class, tough enough for the weekend.', 189.00, 25, 'images/products/street-low.jpg', 'Arok', 1, DATEADD(DAY, -40, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sneakers'), 'Canvas Classic', 'A timeless canvas sneaker with a vulcanised sole. Lightweight, easy to clean and goes with everything.', 129.00, 40, 'images/products/canvas-classic.jpg', 'Kaya', 1, DATEADD(DAY, -38, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sneakers'), 'Urban High-Top', 'High-top sneaker with padded ankle collar and grippy outsole for all-day city wear.', 219.00, 18, 'images/products/urban-high-top.jpg', 'Arok', 1, DATEADD(DAY, -12, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sports'),   'Sprint Pro', 'Responsive running shoe with a lightweight foam midsole and engineered mesh upper for fast training sessions.', 259.00, 30, 'images/products/sprint-pro.jpg', 'Stride', 1, DATEADD(DAY, -35, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sports'),   'Trainer Max', 'Stable gym and cross-training shoe with a wide base, firm heel and flexible forefoot.', 229.00, 22, 'images/products/trainer-max.jpg', 'Stride', 1, DATEADD(DAY, -30, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sports'),   'Cloud Runner', 'Maximum cushioning for long runs. Soft landings and a smooth heel-to-toe transition.', 279.00, 4, 'images/products/cloud-runner.jpg', 'Arok', 1, DATEADD(DAY, -8, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sports'),   'Trail Blazer', 'Trail running shoe with deep lugs, toe protection and a water-resistant upper.', 299.00, 12, 'images/products/trail-blazer.jpg', 'Himal', 1, DATEADD(DAY, -20, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Formal'),   'Oxford Leather', 'Hand-finished full-grain leather Oxford with a closed lacing system and leather sole.', 329.00, 15, 'images/products/oxford-leather.jpg', 'Regent', 1, DATEADD(DAY, -45, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Formal'),   'Derby Classic', 'Versatile black Derby with open lacing for a comfortable fit from office to evening.', 289.00, 3, 'images/products/derby-classic.jpg', 'Regent', 1, DATEADD(DAY, -28, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Formal'),   'Penny Loafer', 'Slip-on suede loafer with a cushioned footbed. Smart-casual comfort without laces.', 249.00, 10, 'images/products/penny-loafer.jpg', 'Regent', 1, DATEADD(DAY, -18, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Boots'),    'Chelsea Boot', 'Classic leather Chelsea boot with elastic side panels and a pull tab for easy on and off.', 349.00, 9, 'images/products/chelsea-boot.jpg', 'Himal', 1, DATEADD(DAY, -33, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Boots'),    'Summit Hiker', 'Waterproof hiking boot with ankle support and a high-traction outsole for rough terrain.', 389.00, 7, 'images/products/summit-hiker.jpg', 'Himal', 1, DATEADD(DAY, -15, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Kids'),     'Kids Dash Runner', 'Bright, lightweight runner for active kids, with a soft collar and non-marking sole.', 119.00, 20, 'images/products/kids-dash-runner.jpg', 'Stride', 1, DATEADD(DAY, -22, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Kids'),     'Kids Easy Strap', 'Hook-and-loop strap sneaker that little ones can put on by themselves.', 99.00, 2, 'images/products/kids-easy-strap.jpg', 'Kaya', 1, DATEADD(DAY, -10, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sandals'),  'Beach Slide', 'Soft, water-friendly slide with a contoured footbed. Perfect for the pool or the beach.', 79.00, 50, 'images/products/beach-slide.jpg', 'Kaya', 1, DATEADD(DAY, -50, GETDATE())),
((SELECT CategoryId FROM Categories WHERE CategoryName = 'Sandals'),  'Comfort Sandal', 'Adjustable strap sandal with arch support for long summer walks.', 109.00, 0, 'images/products/comfort-sandal.jpg', 'Arok', 1, DATEADD(DAY, -5, GETDATE()));
GO

INSERT INTO Coupons (Code, DiscountPercent, ExpiryDate, IsActive) VALUES
('WELCOME10', 10, '2027-12-31', 1),
('AROK20',    20, '2027-12-31', 1),
('OLD5',       5, '2024-01-01', 1);
GO

/* Sample orders (explicit order numbers so ratings can reference them) */
SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderId, UserId, OrderDate, SubTotal, Discount, TotalAmount, PaymentMethod, RecipientName, ContactPhone, ShippingAddress, CouponCode, Status, StatusUpdatedAt) VALUES
(1001, (SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    DATEADD(DAY, -10, GETDATE()), 189.00,  0.00, 189.00, 'Credit / Debit Card', 'Test Member', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', NULL, 'Delivered', DATEADD(DAY, -7, GETDATE())),
(1002, (SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    DATEADD(DAY, -6, GETDATE()),  338.00, 33.80, 304.20, 'Online Banking', 'Test Member', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', 'WELCOME10', 'Delivered', DATEADD(DAY, -3, GETDATE())),
(1003, (SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    DATEADD(DAY, -2, GETDATE()),  229.00,  0.00, 229.00, 'Cash on Delivery', 'Test Member', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', NULL, 'Delivery', DATEADD(DAY, -1, GETDATE())),
(1004, (SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    DATEADD(HOUR, -3, GETDATE()), 329.00,  0.00, 329.00, 'Credit / Debit Card', 'Test Member', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', NULL, 'Pending', DATEADD(HOUR, -3, GETDATE())),
(1005, (SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    DATEADD(DAY, -4, GETDATE()),  258.00,  0.00, 258.00, 'Online Banking', 'Test Member', '0198765432', '12 Jalan Bukit, 57000 Kuala Lumpur', NULL, 'Cancelled', DATEADD(DAY, -4, GETDATE())),
(1006, (SELECT UserId FROM Users WHERE Email = 'aina@example.com'),   DATEADD(DAY, -5, GETDATE()),  219.00,  0.00, 219.00, 'Credit / Debit Card', 'Aina Rahman', '0172233445', '8 Jalan Ampang, 50450 Kuala Lumpur', NULL, 'Delivered', DATEADD(DAY, -2, GETDATE())),
(1007, (SELECT UserId FROM Users WHERE Email = 'daniel@example.com'), DATEADD(DAY, -3, GETDATE()),  578.00,  0.00, 578.00, 'Online Banking', 'Daniel Lee', '0163344556', '21 Jalan SS2/24, 47300 Petaling Jaya', NULL, 'Delivered', DATEADD(DAY, -1, GETDATE())),
(1008, (SELECT UserId FROM Users WHERE Email = 'priya@example.com'),  DATEADD(DAY, -1, GETDATE()),  279.00,  0.00, 279.00, 'Credit / Debit Card', 'Priya Nair', '0124455667', '5 Lorong Maarof, 59000 Bangsar', NULL, 'Delivery', DATEADD(HOUR, -6, GETDATE())),
(1009, (SELECT UserId FROM Users WHERE Email = 'daniel@example.com'), DATEADD(HOUR, -5, GETDATE()), 238.00,  0.00, 238.00, 'Cash on Delivery', 'Daniel Lee', '0163344556', '21 Jalan SS2/24, 47300 Petaling Jaya', NULL, 'Pending', DATEADD(HOUR, -5, GETDATE())),
(1010, (SELECT UserId FROM Users WHERE Email = 'aina@example.com'),   DATEADD(DAY, -6, GETDATE()),  189.00, 37.80, 151.20, 'Online Banking', 'Aina Rahman', '0172233445', '8 Jalan Ampang, 50450 Kuala Lumpur', 'AROK20', 'Delivered', DATEADD(DAY, -4, GETDATE())),
(1011, (SELECT UserId FROM Users WHERE Email = 'priya@example.com'),  DATEADD(HOUR, -1, GETDATE()), 249.00,  0.00, 249.00, 'Credit / Debit Card', 'Priya Nair', '0124455667', '5 Lorong Maarof, 59000 Bangsar', NULL, 'Pending', DATEADD(HOUR, -1, GETDATE()));
SET IDENTITY_INSERT Orders OFF;
GO

INSERT INTO OrderItems (OrderId, ProductId, Size, Quantity, UnitPrice) VALUES
(1001, (SELECT ProductId FROM Products WHERE ProductName = 'Arok Street Low'),  42, 1, 189.00),
(1002, (SELECT ProductId FROM Products WHERE ProductName = 'Sprint Pro'),       41, 1, 259.00),
(1002, (SELECT ProductId FROM Products WHERE ProductName = 'Beach Slide'),      42, 1,  79.00),
(1003, (SELECT ProductId FROM Products WHERE ProductName = 'Trainer Max'),      41, 1, 229.00),
(1004, (SELECT ProductId FROM Products WHERE ProductName = 'Oxford Leather'),   42, 1, 329.00),
(1005, (SELECT ProductId FROM Products WHERE ProductName = 'Canvas Classic'),   40, 2, 129.00),
(1006, (SELECT ProductId FROM Products WHERE ProductName = 'Urban High-Top'),   39, 1, 219.00),
(1007, (SELECT ProductId FROM Products WHERE ProductName = 'Chelsea Boot'),     43, 1, 349.00),
(1007, (SELECT ProductId FROM Products WHERE ProductName = 'Trainer Max'),      43, 1, 229.00),
(1008, (SELECT ProductId FROM Products WHERE ProductName = 'Cloud Runner'),     38, 1, 279.00),
(1009, (SELECT ProductId FROM Products WHERE ProductName = 'Kids Dash Runner'), 31, 2, 119.00),
(1010, (SELECT ProductId FROM Products WHERE ProductName = 'Arok Street Low'),  38, 1, 189.00),
(1011, (SELECT ProductId FROM Products WHERE ProductName = 'Penny Loafer'),     40, 1, 249.00);
GO

INSERT INTO Ratings (UserId, ProductId, OrderId, Stars, Comment, CreatedAt) VALUES
((SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    (SELECT ProductId FROM Products WHERE ProductName = 'Arok Street Low'), 1001, 5, 'Very comfortable for daily walks and the sizing is spot on.', DATEADD(DAY, -6, GETDATE())),
((SELECT UserId FROM Users WHERE Email = 'member@arok.com'),    (SELECT ProductId FROM Products WHERE ProductName = 'Sprint Pro'),      1002, 4, 'Light and fast. Runs slightly narrow, so consider half a size up.', DATEADD(DAY, -2, GETDATE())),
((SELECT UserId FROM Users WHERE Email = 'aina@example.com'),   (SELECT ProductId FROM Products WHERE ProductName = 'Urban High-Top'),  1006, 4, 'Looks great and the grip is good in the rain.', DATEADD(DAY, -1, GETDATE())),
((SELECT UserId FROM Users WHERE Email = 'daniel@example.com'), (SELECT ProductId FROM Products WHERE ProductName = 'Chelsea Boot'),    1007, 5, 'Premium leather, well worth the price. Delivery was quick.', DATEADD(HOUR, -12, GETDATE())),
((SELECT UserId FROM Users WHERE Email = 'aina@example.com'),   (SELECT ProductId FROM Products WHERE ProductName = 'Arok Street Low'), 1010, 4, 'Good value and very easy to clean.', DATEADD(DAY, -3, GETDATE()));
GO

INSERT INTO Wishlist (UserId, ProductId) VALUES
((SELECT UserId FROM Users WHERE Email = 'member@arok.com'), (SELECT ProductId FROM Products WHERE ProductName = 'Chelsea Boot')),
((SELECT UserId FROM Users WHERE Email = 'member@arok.com'), (SELECT ProductId FROM Products WHERE ProductName = 'Cloud Runner'));
GO

INSERT INTO Feedback (Name, Email, Message, CreatedAt) VALUES
('Kevin Tan', 'kevin@example.com', 'The website is very easy to use on my phone. Please add more sizes for the Chelsea Boot.', DATEADD(DAY, -4, GETDATE())),
('Mei Ling',  'meiling@example.com', 'Delivery was fast and the order tracking page is helpful. Would love to see a size guide.', DATEADD(DAY, -1, GETDATE()));
GO
