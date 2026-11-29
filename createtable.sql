/* =========================================
   1. TAO DATABASE
   ========================================= */

IF DB_ID(N'TroChatbotDB') IS NULL
BEGIN
    CREATE DATABASE TroChatbotDB;
END
GO

USE TroChatbotDB;
GO

/* =========================================
   2. BANG LOCATIONS
   Luu dia chi phong tro
   ========================================= */

IF OBJECT_ID(N'dbo.Locations', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Locations
    (
        location_id INT IDENTITY(1,1) PRIMARY KEY,
        province NVARCHAR(100) NOT NULL,
        district NVARCHAR(100) NOT NULL,
        ward NVARCHAR(100) NULL,
        street NVARCHAR(200) NULL,
        address_detail NVARCHAR(300) NULL,
        latitude DECIMAL(10,7) NULL,
        longitude DECIMAL(10,7) NULL
    );
END
GO

/* =========================================
   3. BANG ROOMS
   Luu thong tin phong tro
   ========================================= */

IF OBJECT_ID(N'dbo.Rooms', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Rooms
    (
        room_id INT IDENTITY(1,1) PRIMARY KEY,
        room_code VARCHAR(20) NOT NULL UNIQUE,
        landlord_name NVARCHAR(150) NULL,
        phone NVARCHAR(20) NULL,
        location_id INT NOT NULL,
        room_name NVARCHAR(200) NOT NULL,
        description NVARCHAR(MAX) NULL,
        area DECIMAL(8,2) NOT NULL,
        price DECIMAL(18,0) NOT NULL,
        deposit DECIMAL(18,0) NULL,
        electricity_price DECIMAL(18,0) NULL,
        water_price DECIMAL(18,0) NULL,
        max_people INT NOT NULL DEFAULT 1,
        status NVARCHAR(20) NOT NULL DEFAULT N'available',
        created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

        CONSTRAINT FK_Rooms_Locations
            FOREIGN KEY (location_id)
            REFERENCES dbo.Locations(location_id),

        CONSTRAINT CK_Rooms_Area
            CHECK (area > 0),

        CONSTRAINT CK_Rooms_Price
            CHECK (price >= 0),

        CONSTRAINT CK_Rooms_MaxPeople
            CHECK (max_people > 0),

        CONSTRAINT CK_Rooms_Status
            CHECK (status IN (N'available', N'rented', N'hidden'))
    );
END
GO

/* =========================================
   4. BANG ROOMIMAGES
   Luu duong dan hinh anh phong
   ========================================= */

IF OBJECT_ID(N'dbo.RoomImages', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RoomImages
    (
        image_id INT IDENTITY(1,1) PRIMARY KEY,
        room_id INT NOT NULL,
        image_url NVARCHAR(500) NOT NULL,
        is_primary BIT NOT NULL DEFAULT 0,

        CONSTRAINT FK_RoomImages_Rooms
            FOREIGN KEY (room_id)
            REFERENCES dbo.Rooms(room_id)
            ON DELETE CASCADE
    );
END
GO

/* =========================================
   5. BANG AMENITIES
   Danh sach tien ich
   ========================================= */

IF OBJECT_ID(N'dbo.Amenities', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Amenities
    (
        amenity_id INT IDENTITY(1,1) PRIMARY KEY,
        amenity_name NVARCHAR(100) NOT NULL UNIQUE
    );
END
GO

/* =========================================
   6. BANG ROOMAMENITIES
   Lien ket phong va tien ich
   ========================================= */

IF OBJECT_ID(N'dbo.RoomAmenities', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RoomAmenities
    (
        room_id INT NOT NULL,
        amenity_id INT NOT NULL,

        CONSTRAINT PK_RoomAmenities
            PRIMARY KEY (room_id, amenity_id),

        CONSTRAINT FK_RoomAmenities_Rooms
            FOREIGN KEY (room_id)
            REFERENCES dbo.Rooms(room_id)
            ON DELETE CASCADE,

        CONSTRAINT FK_RoomAmenities_Amenities
            FOREIGN KEY (amenity_id)
            REFERENCES dbo.Amenities(amenity_id)
            ON DELETE CASCADE
    );
END
GO

/* =========================================
   7. BANG CONVERSATIONS
   Luu cac cuoc hoi thoai
   Khong can tai khoan dang nhap
   ========================================= */

IF OBJECT_ID(N'dbo.Conversations', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Conversations
    (
        conversation_id INT IDENTITY(1,1) PRIMARY KEY,
        title NVARCHAR(200) NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
    );
END
GO

/* =========================================
   8. BANG MESSAGES
   Luu noi dung tin nhan
   ========================================= */

IF OBJECT_ID(N'dbo.Messages', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Messages
    (
        message_id INT IDENTITY(1,1) PRIMARY KEY,
        conversation_id INT NOT NULL,
        sender NVARCHAR(20) NOT NULL,
        message_content NVARCHAR(MAX) NOT NULL,
        created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

        CONSTRAINT FK_Messages_Conversations
            FOREIGN KEY (conversation_id)
            REFERENCES dbo.Conversations(conversation_id)
            ON DELETE CASCADE,

        CONSTRAINT CK_Messages_Sender
            CHECK (sender IN (N'user', N'assistant'))
    );
END
GO

/* =========================================
   9. TAO INDEX DE TANG TOC TRUY VAN
   ========================================= */

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Rooms_Price_Status'
      AND object_id = OBJECT_ID(N'dbo.Rooms')
)
BEGIN
    CREATE INDEX IX_Rooms_Price_Status
    ON dbo.Rooms(status, price);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Rooms_Location'
      AND object_id = OBJECT_ID(N'dbo.Rooms')
)
BEGIN
    CREATE INDEX IX_Rooms_Location
    ON dbo.Rooms(location_id);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Messages_Conversation'
      AND object_id = OBJECT_ID(N'dbo.Messages')
)
BEGIN
    CREATE INDEX IX_Messages_Conversation
    ON dbo.Messages(conversation_id, created_at);
END
GO
/* Gần trường đại học */
USE TroChatbotDB;
GO

ALTER TABLE Locations
ADD nearby_universities NVARCHAR(500) NULL;
GO