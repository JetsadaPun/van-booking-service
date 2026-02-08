-- 1. ตารางผู้ใช้งาน (Users)
-- รองรับการเก็บ BCrypt Hashed Password (ความยาว 255 เพื่อความปลอดภัย)
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    role VARCHAR(20) NOT NULL CHECK (role IN ('PASSENGER', 'DRIVER', 'ADMIN')),
    phone_number VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. ตารางรถตู้ (Vehicles)
-- สำหรับคนขับลงทะเบียนรถ และแอดมินจัดการคลังรถ
CREATE TABLE vehicles (
    id SERIAL PRIMARY KEY,
    plate_number VARCHAR(20) UNIQUE NOT NULL,
    model VARCHAR(50),
    capacity INTEGER DEFAULT 13,
    owner_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

-- 4. ตารางรอบรถ (Schedules)
-- ฟีเจอร์ดูตารางเดินรถและให้คนขับเลือกสายการเดินทาง
CREATE TABLE schedules (
    id SERIAL PRIMARY KEY,
    route_id INTEGER REFERENCES routes(id),
    driver_id INTEGER REFERENCES users(id),
    vehicle_id INTEGER REFERENCES vehicles(id),
    departure_time TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'AVAILABLE'
);

-- 5. ตารางจองตั๋ว (Bookings)
-- ฟีเจอร์จอง คืน เลื่อนตั๋ว และเลือกที่นั่ง
CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    schedule_id INTEGER REFERENCES schedules(id) ON DELETE CASCADE,
    
    -- ข้อมูลการจอง
    seat_number INTEGER NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING', -- PENDING, CONFIRMED, CANCELLED, COMPLETED
    total_price DECIMAL(10, 2) NOT NULL,
    
    -- จุดรับ (Pickup) สำหรับปักหมุด Google Maps
    pickup_point TEXT NOT NULL,
    pickup_lat DECIMAL(10, 8),
    pickup_lng DECIMAL(11, 8),
    
    -- จุดส่ง (Drop-off) เพิ่มเข้ามาเพื่อให้ครบ Loop การเดินทาง
    dropoff_point TEXT,
    dropoff_lat DECIMAL(10, 8),
    dropoff_lng DECIMAL(11, 8),
    
    -- ข้อมูลเพิ่มเติม
    contact_phone VARCHAR(15),
    remark TEXT, -- หมายเหตุ เช่น "รอหน้าเซเว่น"
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. ตารางบันทึกการทำงาน (System Logs)
-- สำหรับแอดมินดู Logs การดำเนินการ
CREATE TABLE system_logs (
    id SERIAL PRIMARY KEY,
    action TEXT NOT NULL,
    performed_by INTEGER REFERENCES users(id),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. ตารางแจ้งปัญหาและเบิกเงิน (Requests)
-- สำหรับฟีเจอร์แจ้งปัญหาและเบิกเงินของคนขับ
CREATE TABLE driver_requests (
    id SERIAL PRIMARY KEY,
    driver_id INTEGER REFERENCES users(id),
    request_type VARCHAR(20), -- 'PAYOUT', 'ISSUE'
    description TEXT,
    status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE stations (
    id SERIAL PRIMARY KEY,
    province VARCHAR(100) NOT NULL,
    station_name VARCHAR(255) NOT NULL,
    is_main_hub BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE routes (
    id SERIAL PRIMARY KEY,
    origin_station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    destination_station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    base_price DECIMAL(10, 2) NOT NULL,
    estimated_duration INTEGER, -- เวลาเดินทางนาที
    is_active BOOLEAN DEFAULT true
);

INSERT INTO stations (province, station_name, is_main_hub) VALUES

-- 1. จังหวัดนครปฐม (Nakhon Pathom)

('Nakhon Pathom', 'มหาวิทยาลัยเกษตรศาสตร์ กำแพงแสน', true),

('Nakhon Pathom', 'องค์พระปฐมเจดีย์', true),

('Nakhon Pathom', 'มหาวิทยาลัยมหิดล ศาลายา', true),

('Nakhon Pathom', 'มหาวิทยาลัยศิลปากร / พระราชวังสนามจันทร์', false),

('Nakhon Pathom', 'เซ็นทรัล นครปฐม', false),

('Nakhon Pathom', 'ตลาดท่านา (นครชัยศรี)', false),

-- 2. จังหวัดนนทบุรี (Nonthaburi)

('Nonthaburi', 'เซ็นทรัล เวสต์เกต (บางใหญ่)', true),

('Nonthaburi', 'เดอะมอลล์ งามวงศ์วาน', true),

('Nonthaburi', 'เมืองทองธานี (อิมแพ็ค)', false),

('Nonthaburi', 'ปากเกร็ด / แจ้งวัฒนะ', false),

('Nonthaburi', 'สถานีรถไฟฟ้า MRT สายสีม่วง', false),

-- 3. จังหวัดปทุมธานี (Pathum Thani)

('Pathum Thani', 'ฟิวเจอร์พาร์ค รังสิต', true),

('Pathum Thani', 'มหาวิทยาลัยธรรมศาสตร์ / รพ.ธรรมศาสตร์', true),

('Pathum Thani', 'มหาวิทยาลัยกรุงเทพ (รังสิต)', false),

('Pathum Thani', 'นิคมอุตสาหกรรมนวนคร', false),

-- 4. กรุงเทพมหานคร (Bangkok)

('Bangkok', 'มหาวิทยาลัยเกษตรศาสตร์ บางเขน', true), -- เพิ่ม มก. บางเขน เป็น Hub

('Bangkok', 'อนุสาวรีย์ชัยสมรภูมิ', true),

('Bangkok', 'สถานีกลางกรุงเทพอภิวัฒน์ (บางซื่อ)', true),

('Bangkok', 'สถานีขนส่งหมอชิต 2 (ตึก D)', true),

('Bangkok', 'สถานีขนส่งสายใต้ใหม่ (บรมฯ)', true),

('Bangkok', 'สนามบินดอนเมือง', false),

('Bangkok', 'เอกมัย', true);

TRUNCATE TABLE routes RESTART IDENTITY CASCADE;

INSERT INTO routes (origin_station_id, destination_station_id, base_price, estimated_duration) VALUES
-- สายหลักที่เคยรันไปแล้ว
(1, 16, 100.00, 90), (16, 1, 100.00, 90),   -- มก.กำแพงแสน <-> มก.บางเขน
(1, 17, 120.00, 120), (17, 1, 120.00, 120), -- มก.กำแพงแสน <-> อนุสาวรีย์ฯ
(12, 19, 45.00, 40), (19, 12, 45.00, 40),   -- ฟิวเจอร์ฯ <-> หมอชิต 2
(7, 2, 80.00, 60), (2, 7, 80.00, 60),       -- เวสต์เกต <-> องค์พระฯ

-- สายเก็บตกที่เพิ่มใหม่
(3, 17, 40.00, 50), (17, 3, 40.00, 50),     -- มหิดล ศาลายา <-> อนุสาวรีย์ฯ
(4, 20, 60.00, 80), (20, 4, 60.00, 80),     -- ศิลปากร <-> สายใต้ใหม่
(5, 20, 60.00, 70), (20, 5, 60.00, 70),     -- เซ็นทรัล นครปฐม <-> สายใต้ใหม่
(6, 20, 50.00, 60), (20, 6, 50.00, 60),     -- ตลาดท่านา <-> สายใต้ใหม่
(8, 17, 35.00, 40), (17, 8, 35.00, 40),     -- เดอะมอลล์ <-> อนุสาวรีย์ฯ
(9, 19, 40.00, 45), (19, 9, 40.00, 45),     -- เมืองทอง <-> หมอชิต 2
(10, 17, 45.00, 50), (17, 10, 45.00, 50),   -- ปากเกร็ด <-> อนุสาวรีย์ฯ
(11, 7, 20.00, 20), (7, 11, 20.00, 20),     -- MRT ม่วง <-> เวสต์เกต
(13, 17, 45.00, 70), (17, 13, 45.00, 70),   -- มธ.รังสิต <-> อนุสาวรีย์ฯ
(14, 19, 45.00, 60), (19, 14, 45.00, 60),   -- ม.กรุงเทพ <-> หมอชิต 2
(15, 12, 30.00, 25), (12, 15, 30.00, 25),   -- นวนคร <-> ฟิวเจอร์ฯ
(18, 12, 50.00, 50), (12, 18, 50.00, 50),   -- บางซื่อ <-> ฟิวเจอร์ฯ
(21, 19, 30.00, 30), (19, 21, 30.00, 30),   -- ดอนเมือง <-> หมอชิต 2
(22, 12, 60.00, 80), (12, 22, 60.00, 80);   -- เอกมัย <-> ฟิวเจอร์ฯ


-- ดูรายการเที่ยวรถ
SELECT 
    r.id AS route_no,
    s_orig.station_name AS origin,
    s_dest.station_name AS destination,
    r.base_price AS price,
    r.estimated_duration AS duration
FROM routes r
JOIN stations s_orig ON r.origin_station_id = s_orig.id
JOIN stations s_dest ON r.destination_station_id = s_dest.id
ORDER BY r.id;