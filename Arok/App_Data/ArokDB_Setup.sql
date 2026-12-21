/* =====================================================================
   Arok Shoe Store - Database setup script (SQL Server / LocalDB)
   ---------------------------------------------------------------------
   This script is run automatically the first time the website starts
   (see App_Code/DbInitializer.cs). It creates App_Data\ArokDB.mdf,
   builds all tables with their constraints and creates the default categories.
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
   Starting data: category names only. Add real products in the admin area.
   There are no built-in user
   accounts - the administrator is created on startup from AdminEmail /
   AdminPassword in Web.config (see UserRepository.EnsureAdmin), and
   everyone who registers on the website is a member.
   ------------------------------------------------------------------ */

INSERT INTO Categories (CategoryName, Description) VALUES
('Sneakers', 'Everyday casual sneakers for street and campus.'),
('Sports',   'Running and training shoes built for performance.'),
('Formal',   'Leather shoes for office, weddings and events.'),
('Boots',    'Durable boots for city style and outdoor trails.'),
('Kids',     'Light, comfortable shoes for growing feet.'),
('Sandals',  'Slides and sandals for warm days.');
GO
