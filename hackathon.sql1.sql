-- PHẦN 1: TẠO CƠ SỞ DỮ LIỆU VÀ CÁC BẢNG
CREATE DATABASE SanDauGiaTrucTiep;
USE SanDauGiaTrucTiep;

-- Tạo bảng Users
CREATE TABLE Users (
    user_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15) NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    join_date DATE NOT NULL
);

-- Thêm cột location
ALTER TABLE Users ADD location VARCHAR(100);

-- Tạo bảng Auction_Items
CREATE TABLE Auction_Items (
    item_id VARCHAR(5) PRIMARY KEY,
    item_name VARCHAR(100) UNIQUE NOT NULL,
    category VARCHAR(50) NOT NULL,
    start_price DECIMAL(15,2) NOT NULL,
    end_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

-- Tạo bảng Bids
CREATE TABLE Bids (
    bid_id INT AUTO_INCREMENT PRIMARY KEY,
    item_id VARCHAR(5) NOT NULL,
    user_id VARCHAR(5) NOT NULL,
    bid_amount DECIMAL(15,2) CHECK (bid_amount > 0),
    bid_time DATETIME NOT NULL,
    CONSTRAINT fk_item FOREIGN KEY (item_id) REFERENCES Auction_Items(item_id),
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT uq_item_user UNIQUE (item_id, user_id)
);

-- Tạo bảng Winners
CREATE TABLE Winners (
    winner_id INT AUTO_INCREMENT PRIMARY KEY,
    item_id VARCHAR(5) UNIQUE NOT NULL,
    user_id VARCHAR(5) NOT NULL,
    final_price DECIMAL(15,2) NOT NULL,
    win_date DATE NOT NULL,
    CONSTRAINT fk_win_item FOREIGN KEY (item_id) REFERENCES Auction_Items(item_id),
    CONSTRAINT fk_win_user FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- PHẦN 1B: CHÈN DỮ LIỆU
INSERT INTO Users VALUES
('U01', 'Nguyễn Anh Quân', 'quan.na@gmail.com', '0912345678', 'Premium', '2025-01-10', 'Hà Nội'),
('U02', 'Trần Minh Tú', 'tu.tm@gmail.com', '0987654321', 'Standard', '2025-02-15', 'TP.HCM'),
('U03', 'Lê Thu Thủy', 'thuy.lt@gmail.com', '0978123456', 'Premium', '2025-03-20', 'Đà Nẵng'),
('U04', 'Phạm Gia Bảo', 'bao.pg@gmail.com', '0909876543', 'Standard', '2025-04-12', 'Huế');

INSERT INTO Auction_Items VALUES
('I01', 'Rolex Datejust 1970', 'Jewelry', 50000000, '2025-11-20 20:00:00', 'Active'),
('I02', 'Tranh sơn dầu Phố Cổ', 'Art', 15000000, '2025-11-21 18:00:00', 'Active'),
('I03', 'Macbook Pro M3 Max', 'Tech', 35000000, '2025-11-15 10:00:00', 'Closed'),
('I04', 'Rượu vang đỏ 1990', 'Collectible', 10000000, '2025-12-05 21:00:00', 'Active');

INSERT INTO Bids (bid_id, item_id, user_id, bid_amount, bid_time) VALUES
(1, 'I01', 'U01', 55000000, '2025-11-10 09:00:00'),
(2, 'I02', 'U02', 16000000, '2025-11-10 10:30:00'),
(3, 'I01', 'U03', 60000000, '2025-11-11 14:00:00'),
(4, 'I03', 'U04', 36000000, '2025-11-12 08:00:00'),
(5, 'I02', 'U01', 17500000, '2025-11-12 15:20:00');

-- PHẦN 1C: CẬP NHẬT & XOÁ DỮ LIỆU
UPDATE Auction_Items
SET start_price = start_price * 1.15
WHERE item_id = 'I01';

UPDATE Users
SET account_type = 'VIP'
WHERE user_id = 'U02';

DELETE FROM Bids
WHERE bid_amount < 15000000;

-- PHẦN 2: TRUY VẤN CƠ BẢN
SELECT * FROM Auction_Items
WHERE category IN ('Tech', 'Jewelry');

SELECT full_name, email FROM Users
WHERE full_name LIKE '%a%';

SELECT item_id, item_name, end_time
FROM Auction_Items
ORDER BY end_time ASC;

SELECT * FROM Auction_Items
ORDER BY start_price DESC
LIMIT 3;

SELECT item_name, category
FROM Auction_Items
LIMIT 1, 2;

UPDATE Auction_Items
SET start_price = start_price * 0.9
WHERE HOUR(end_time) < 12;

UPDATE Users
SET full_name = LOWER(full_name);

DELETE FROM Auction_Items
WHERE status = 'Canceled';

-- PHẦN 3: TRUY VẤN NÂNG CAO
SELECT b.bid_id, u.full_name, i.item_name, b.bid_amount
FROM Bids b
JOIN Users u ON b.user_id = u.user_id
JOIN Auction_Items i ON b.item_id = i.item_id
WHERE i.status = 'Active';

SELECT i.item_name, u.full_name
FROM Auction_Items i
LEFT JOIN Bids b ON i.item_id = b.item_id
LEFT JOIN Users u ON b.user_id = u.user_id;

SELECT item_id, SUM(bid_amount) AS total_bid
FROM Bids
GROUP BY item_id;

SELECT user_id, COUNT(DISTINCT item_id) AS so_san_pham
FROM Bids
GROUP BY user_id
HAVING COUNT(DISTINCT item_id) >= 2;

SELECT * FROM Bids
WHERE bid_amount < (SELECT AVG(bid_amount) FROM Bids);

SELECT DISTINCT u.full_name, u.account_type
FROM Users u
JOIN Bids b ON u.user_id = b.user_id
JOIN Auction_Items i ON b.item_id = i.item_id
WHERE i.item_name = 'Rolex Datejust 1970';

SELECT * FROM Auction_Items
WHERE MONTH(end_time) = 11 AND YEAR(end_time) = 2025;

SELECT i.item_name, u.full_name, b.bid_amount
FROM Bids b
JOIN Users u ON b.user_id = u.user_id
JOIN Auction_Items i ON b.item_id = i.item_id
WHERE b.bid_amount = (
    SELECT MAX(b2.bid_amount)
    FROM Bids b2
    WHERE b2.item_id = i.item_id
);
