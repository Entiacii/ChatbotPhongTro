USE TroChatbotDB;
GO

/* THEM DIA DIEM */

IF NOT EXISTS (
    SELECT 1 FROM dbo.Locations
    WHERE district = N'Cầu Giấy'
      AND street = N'Xuân Thủy'
)
INSERT INTO dbo.Locations
(province, district, ward, street, address_detail)
VALUES
(N'Hà Nội', N'Cầu Giấy', N'Dịch Vọng Hậu',
 N'Xuân Thủy', N'Gần Đại học Quốc gia Hà Nội');

IF NOT EXISTS (
    SELECT 1 FROM dbo.Locations
    WHERE district = N'Cầu Giấy'
      AND street = N'Trần Thái Tông'
)
INSERT INTO dbo.Locations
(province, district, ward, street, address_detail)
VALUES
(N'Hà Nội', N'Cầu Giấy', N'Dịch Vọng',
 N'Trần Thái Tông', N'Gần công viên Cầu Giấy');

IF NOT EXISTS (
    SELECT 1 FROM dbo.Locations
    WHERE district = N'Thanh Xuân'
      AND street = N'Nguyễn Trãi'
)
INSERT INTO dbo.Locations
(province, district, ward, street, address_detail)
VALUES
(N'Hà Nội', N'Thanh Xuân', N'Thượng Đình',
 N'Nguyễn Trãi', N'Gần Đại học Khoa học Tự nhiên');

IF NOT EXISTS (
    SELECT 1 FROM dbo.Locations
    WHERE district = N'Đống Đa'
      AND street = N'Tây Sơn'
)
INSERT INTO dbo.Locations
(province, district, ward, street, address_detail)
VALUES
(N'Hà Nội', N'Đống Đa', N'Quang Trung',
 N'Tây Sơn', N'Gần Đại học Thủy Lợi');


/* THEM TIEN ICH */

INSERT INTO dbo.Amenities(amenity_name)
SELECT v.amenity_name
FROM (VALUES
    (N'Điều hòa'),
    (N'WC riêng'),
    (N'Ban công'),
    (N'Giường'),
    (N'Tủ lạnh'),
    (N'Máy giặt'),
    (N'Nóng lạnh'),
    (N'Wifi'),
    (N'Chỗ để xe')
) AS v(amenity_name)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Amenities a
    WHERE a.amenity_name = v.amenity_name
);


/* THEM PHONG TRO MAU */

IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE room_code = 'PT001')
INSERT INTO dbo.Rooms
(room_code, landlord_name, phone, location_id,
 room_name, description, area, price, deposit,
 electricity_price, water_price, max_people, status)
SELECT 'PT001', N'Nguyễn Văn A', '0901234567', location_id,
       N'Phòng trọ Xuân Thủy',
       N'Phòng sạch sẽ, thoáng mát, gần trường đại học.',
       25, 2500000, 2500000, 3500, 30000, 2, N'available'
FROM dbo.Locations
WHERE district = N'Cầu Giấy' AND street = N'Xuân Thủy';

IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE room_code = 'PT002')
INSERT INTO dbo.Rooms
(room_code, landlord_name, phone, location_id,
 room_name, description, area, price, deposit,
 electricity_price, water_price, max_people, status)
SELECT 'PT002', N'Trần Văn B', '0902345678', location_id,
       N'Phòng trọ Trần Thái Tông',
       N'Phòng có ban công, nhiều ánh sáng tự nhiên.',
       30, 3200000, 3200000, 3500, 30000, 3, N'available'
FROM dbo.Locations
WHERE district = N'Cầu Giấy' AND street = N'Trần Thái Tông';

IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE room_code = 'PT003')
INSERT INTO dbo.Rooms
(room_code, landlord_name, phone, location_id,
 room_name, description, area, price, deposit,
 electricity_price, water_price, max_people, status)
SELECT 'PT003', N'Lê Văn C', '0903456789', location_id,
       N'Phòng trọ Nguyễn Trãi',
       N'Phòng rộng, phù hợp cho sinh viên ở ghép.',
       35, 2800000, 2800000, 4000, 30000, 3, N'available'
FROM dbo.Locations
WHERE district = N'Thanh Xuân' AND street = N'Nguyễn Trãi';

IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE room_code = 'PT004')
INSERT INTO dbo.Rooms
(room_code, landlord_name, phone, location_id,
 room_name, description, area, price, deposit,
 electricity_price, water_price, max_people, status)
SELECT 'PT004', N'Phạm Văn D', '0904567890', location_id,
       N'Phòng trọ Tây Sơn',
       N'Phòng đầy đủ tiện nghi, gần các trường đại học.',
       22, 2200000, 2200000, 3500, 30000, 2, N'available'
FROM dbo.Locations
WHERE district = N'Đống Đa' AND street = N'Tây Sơn';

IF NOT EXISTS (SELECT 1 FROM dbo.Rooms WHERE room_code = 'PT005')
INSERT INTO dbo.Rooms
(room_code, landlord_name, phone, location_id,
 room_name, description, area, price, deposit,
 electricity_price, water_price, max_people, status)
SELECT 'PT005', N'Hoàng Văn E', '0905678901', location_id,
       N'Phòng trọ Cầu Giấy giá rẻ',
       N'Phòng cơ bản, giá hợp lý.',
       18, 1800000, 1800000, 3500, 30000, 2, N'available'
FROM dbo.Locations
WHERE district = N'Cầu Giấy' AND street = N'Xuân Thủy';


/* GAN TIEN ICH CHO CAC PHONG */

-- PT001: Dieu hoa, WC rieng, Nong lanh, Wifi
INSERT INTO dbo.RoomAmenities(room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM dbo.Rooms r
CROSS JOIN dbo.Amenities a
WHERE r.room_code = 'PT001'
  AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Nóng lạnh', N'Wifi')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RoomAmenities ra
      WHERE ra.room_id = r.room_id
        AND ra.amenity_id = a.amenity_id
  );

-- PT002: Dieu hoa, WC rieng, Ban cong, May giat
INSERT INTO dbo.RoomAmenities(room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM dbo.Rooms r
CROSS JOIN dbo.Amenities a
WHERE r.room_code = 'PT002'
  AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Ban công', N'Máy giặt')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RoomAmenities ra
      WHERE ra.room_id = r.room_id
        AND ra.amenity_id = a.amenity_id
  );

-- PT003: Dieu hoa, WC rieng, Giuong, Cho de xe
INSERT INTO dbo.RoomAmenities(room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM dbo.Rooms r
CROSS JOIN dbo.Amenities a
WHERE r.room_code = 'PT003'
  AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Giường', N'Chỗ để xe')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RoomAmenities ra
      WHERE ra.room_id = r.room_id
        AND ra.amenity_id = a.amenity_id
  );

-- PT004: WC rieng, Nong lanh, Wifi
INSERT INTO dbo.RoomAmenities(room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM dbo.Rooms r
CROSS JOIN dbo.Amenities a
WHERE r.room_code = 'PT004'
  AND a.amenity_name IN (N'WC riêng', N'Nóng lạnh', N'Wifi')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RoomAmenities ra
      WHERE ra.room_id = r.room_id
        AND ra.amenity_id = a.amenity_id
  );

-- PT005: Dieu hoa, WC rieng
INSERT INTO dbo.RoomAmenities(room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM dbo.Rooms r
CROSS JOIN dbo.Amenities a
WHERE r.room_code = 'PT005'
  AND a.amenity_name IN (N'Điều hòa', N'WC riêng')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RoomAmenities ra
      WHERE ra.room_id = r.room_id
        AND ra.amenity_id = a.amenity_id
  );
GO

USE TroChatbotDB;
GO

-- =====================================================
-- PHONG PT006
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Cầu Giấy'
      AND street = N'Hồ Tùng Mậu'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Cầu Giấy', N'Mai Dịch',
     N'Hồ Tùng Mậu', N'Số 12, ngõ 45',
     N'Đại học Quốc gia Hà Nội, Đại học Thương mại');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT006')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT006', N'Nguyễn Văn A', '0901000006', location_id,
    N'Phòng trọ Hồ Tùng Mậu',
    N'Phòng trọ gần khu vực các trường đại học',
    24, 2600000, 2600000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Cầu Giấy' AND street = N'Hồ Tùng Mậu';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT006'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Wifi', N'Nóng lạnh')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT007
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Cầu Giấy'
      AND street = N'Phạm Văn Đồng'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Cầu Giấy', N'Mai Dịch',
     N'Phạm Văn Đồng', N'Số 28, ngách 15',
     N'Đại học Thương mại, Đại học Sư phạm Hà Nội');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT007')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT007', N'Trần Văn B', '0901000007', location_id,
    N'Phòng trọ Phạm Văn Đồng',
    N'Phòng thoáng mát, có điều hòa và WC riêng',
    28, 3000000, 3000000, 4000, 35000, 3, N'available'
    FROM Locations
    WHERE district = N'Cầu Giấy' AND street = N'Phạm Văn Đồng';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT007'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Ban công', N'Giường')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT008
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Thanh Xuân'
      AND street = N'Nguyễn Xiển'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Thanh Xuân', N'Hạ Đình',
     N'Nguyễn Xiển', N'Số 16, ngõ 214',
     N'Đại học Thăng Long');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT008')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT008', N'Lê Văn C', '0901000008', location_id,
    N'Phòng trọ Nguyễn Xiển',
    N'Phòng rộng, phù hợp sinh viên',
    32, 2800000, 2800000, 4000, 35000, 3, N'available'
    FROM Locations
    WHERE district = N'Thanh Xuân' AND street = N'Nguyễn Xiển';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT008'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Chỗ để xe')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT009
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Thanh Xuân'
      AND street = N'Khương Đình'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Thanh Xuân', N'Khương Đình',
     N'Khương Đình', N'Số 35, ngách 12',
     N'Đại học Khoa học Xã hội và Nhân văn');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT009')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT009', N'Phạm Văn D', '0901000009', location_id,
    N'Phòng trọ Khương Đình',
    N'Phòng có ban công, nhiều ánh sáng',
    30, 3200000, 3200000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Thanh Xuân' AND street = N'Khương Đình';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT009'
AND a.amenity_name IN (N'Điều hòa', N'Ban công', N'WC riêng', N'Máy giặt')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT010
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Đống Đa'
      AND street = N'Chùa Bộc'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Đống Đa', N'Trung Liệt',
     N'Chùa Bộc', N'Số 20, ngõ 165',
     N'Đại học Thủy lợi, Đại học Công đoàn');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT010')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT010', N'Hoàng Văn E', '0901000010', location_id,
    N'Phòng trọ Chùa Bộc',
    N'Phòng nhỏ gọn, thuận tiện đi học',
    20, 2500000, 2500000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Đống Đa' AND street = N'Chùa Bộc';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT010'
AND a.amenity_name IN (N'WC riêng', N'Wifi', N'Nóng lạnh')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT011
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Đống Đa'
      AND street = N'Tôn Thất Tùng'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Đống Đa', N'Trung Tự',
     N'Tôn Thất Tùng', N'Số 42, ngõ 10',
     N'Đại học Y Hà Nội');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT011')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT011', N'Đỗ Văn F', '0901000011', location_id,
    N'Phòng trọ Tôn Thất Tùng',
    N'Phòng có nóng lạnh và giường',
    26, 3500000, 3500000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Đống Đa' AND street = N'Tôn Thất Tùng';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT011'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Giường', N'Nóng lạnh')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT012
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Hà Đông'
      AND street = N'Nguyễn Trãi'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Hà Đông', N'Văn Quán',
     N'Nguyễn Trãi', N'Số 18, ngõ 8',
     N'Học viện An ninh Nhân dân, Đại học Kiến trúc Hà Nội');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT012')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT012', N'Bùi Văn G', '0901000012', location_id,
    N'Phòng trọ Nguyễn Trãi',
    N'Phòng giá hợp lý, có chỗ để xe',
    22, 1900000, 1900000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Hà Đông' AND street = N'Nguyễn Trãi';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT012'
AND a.amenity_name IN (N'WC riêng', N'Chỗ để xe', N'Wifi')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT013
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Hà Đông'
      AND street = N'Trần Phú'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Hà Đông', N'Mộ Lao',
     N'Trần Phú', N'Số 25, ngõ 6',
     N'Học viện Công nghệ Bưu chính Viễn thông');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT013')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT013', N'Vũ Văn H', '0901000013', location_id,
    N'Phòng trọ Trần Phú',
    N'Phòng rộng, có máy giặt và điều hòa',
    35, 3800000, 3800000, 4000, 35000, 3, N'available'
    FROM Locations
    WHERE district = N'Hà Đông' AND street = N'Trần Phú';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT013'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Máy giặt', N'Ban công')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT014
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Hai Bà Trưng'
      AND street = N'Bạch Mai'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Hai Bà Trưng', N'Bạch Mai',
     N'Bạch Mai', N'Số 32, ngõ 90',
     N'Đại học Bách khoa Hà Nội, Đại học Kinh tế Quốc dân');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT014')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT014', N'Ngô Văn I', '0901000014', location_id,
    N'Phòng trọ Bạch Mai',
    N'Phòng gần các trường đại học, có WC riêng',
    23, 2900000, 2900000, 4000, 35000, 2, N'available'
    FROM Locations
    WHERE district = N'Hai Bà Trưng' AND street = N'Bạch Mai';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT014'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Wifi')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- PHONG PT015
-- =====================================================

IF NOT EXISTS (
    SELECT 1 FROM Locations
    WHERE district = N'Hai Bà Trưng'
      AND street = N'Minh Khai'
)
BEGIN
    INSERT INTO Locations
    (province, district, ward, street, address_detail, nearby_universities)
    VALUES
    (N'Hà Nội', N'Hai Bà Trưng', N'Vĩnh Tuy',
     N'Minh Khai', N'Số 15, ngõ 112',
     N'Đại học Kinh doanh và Công nghệ Hà Nội');
END;

IF NOT EXISTS (SELECT 1 FROM Rooms WHERE room_code = 'PT015')
BEGIN
    INSERT INTO Rooms
    (room_code, landlord_name, phone, location_id,
     room_name, description, area, price, deposit,
     electricity_price, water_price, max_people, status)
    SELECT
    'PT015', N'Phan Văn K', '0901000015', location_id,
    N'Phòng trọ Minh Khai',
    N'Phòng có ban công, điều hòa và nóng lạnh',
    40, 4500000, 4500000, 4000, 35000, 4, N'available'
    FROM Locations
    WHERE district = N'Hai Bà Trưng' AND street = N'Minh Khai';
END;

INSERT INTO RoomAmenities (room_id, amenity_id)
SELECT r.room_id, a.amenity_id
FROM Rooms r CROSS JOIN Amenities a
WHERE r.room_code = 'PT015'
AND a.amenity_name IN (N'Điều hòa', N'WC riêng', N'Ban công',
                       N'Nóng lạnh', N'Tủ lạnh')
AND NOT EXISTS (
    SELECT 1 FROM RoomAmenities ra
    WHERE ra.room_id = r.room_id AND ra.amenity_id = a.amenity_id
);
GO

-- =====================================================
-- KIEM TRA 15 PHONG TRO
-- =====================================================

SELECT
    r.room_code AS [Mã phòng],
    r.room_name AS [Tên phòng],
    l.district AS [Quận],
    l.street AS [Đường],
    l.address_detail AS [Địa chỉ chi tiết],
    l.nearby_universities AS [Trường đại học gần đó],
    r.area AS [Diện tích],
    r.price AS [Giá thuê],
    r.max_people AS [Số người tối đa],
    STRING_AGG(a.amenity_name, N', ') AS [Tiện ích],
    r.status AS [Trạng thái]
FROM Rooms r
JOIN Locations l ON r.location_id = l.location_id
LEFT JOIN RoomAmenities ra ON r.room_id = ra.room_id
LEFT JOIN Amenities a ON ra.amenity_id = a.amenity_id
GROUP BY
    r.room_code, r.room_name, l.district, l.street,
    l.address_detail, l.nearby_universities,
    r.area, r.price, r.max_people, r.status
ORDER BY r.room_code;
GO


USE TroChatbotDB;
GO

-- Bổ sung cột lưu địa điểm gần phòng nếu chưa có
IF COL_LENGTH('dbo.Locations', 'nearby_places') IS NULL
BEGIN
    ALTER TABLE Locations
    ADD nearby_places NVARCHAR(500) NULL;
END;
GO

-- PT001
UPDATE l
SET
    address_detail = N'Số 15, ngõ 123',
    nearby_universities = N'Gần Đại học Quốc gia Hà Nội'
FROM Locations l
JOIN Rooms r ON r.location_id = l.location_id
WHERE r.room_code = 'PT001';

-- PT002
UPDATE l
SET
    address_detail = N'Số 28, ngõ 45',
    nearby_places = N'Gần Công viên Cầu Giấy'
FROM Locations l
JOIN Rooms r ON r.location_id = l.location_id
WHERE r.room_code = 'PT002';

-- PT003
UPDATE l
SET
    address_detail = N'Số 10, ngõ 72',
    nearby_universities = N'Gần Đại học Khoa học Tự nhiên'
FROM Locations l
JOIN Rooms r ON r.location_id = l.location_id
WHERE r.room_code = 'PT003';

-- PT004
UPDATE l
SET
    address_detail = N'Số 36, ngõ 29',
    nearby_universities = N'Gần Đại học Thủy Lợi'
FROM Locations l
JOIN Rooms r ON r.location_id = l.location_id
WHERE r.room_code = 'PT004';

-- PT005
UPDATE l
SET
    address_detail = N'Số 8, ngõ 85',
    nearby_universities = N'Gần Đại học Quốc gia Hà Nội'
FROM Locations l
JOIN Rooms r ON r.location_id = l.location_id
WHERE r.room_code = 'PT005';
GO
