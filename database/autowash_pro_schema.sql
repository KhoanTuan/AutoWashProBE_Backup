-- =========================================================================================
-- TRƯỜNG ĐẠI HỌC FPT - HỆ THỐNG QUẢN TRỊ TRẠM RỬA XE TỰ ĐỘNG AUTOWASH PRO
-- =========================================================================================
-- BẢN ĐẶC TẢ CHI TIẾT CƠ SỞ DỮ LIỆU CHUẨN HÓA MỨC TỐI CAO 3NF
-- Database Engine: PostgreSQL 15+
-- Generated: 2026-06-12
-- Total Entities: 23 Tables
-- =========================================================================================

-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  PHẦN 0: KHỞI TẠO DATABASE & THIẾT LẬP MÔI TRƯỜNG              ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- Tạo database (chạy riêng nếu cần)
-- CREATE DATABASE autowash_pro
--     WITH ENCODING = 'UTF8'
--     LC_COLLATE = 'en_US.UTF-8'
--     LC_CTYPE = 'en_US.UTF-8'
--     TEMPLATE = template0;

-- Kích hoạt extension hỗ trợ
CREATE EXTENSION IF NOT EXISTS "pgcrypto";   -- Hỗ trợ gen_random_uuid() & crypt()

-- Xóa toàn bộ bảng cũ nếu tồn tại (thứ tự ngược theo dependency)
DROP TABLE IF EXISTS ai_analytics_report    CASCADE;
DROP TABLE IF EXISTS financial_ledger       CASCADE;
DROP TABLE IF EXISTS shift_closure          CASCADE;
DROP TABLE IF EXISTS customer_promotion     CASCADE;
DROP TABLE IF EXISTS promotion              CASCADE;
DROP TABLE IF EXISTS feedback               CASCADE;
DROP TABLE IF EXISTS loyalty_transaction    CASCADE;
DROP TABLE IF EXISTS task_checklist         CASCADE;
DROP TABLE IF EXISTS waiting_queue          CASCADE;
DROP TABLE IF EXISTS booking_item           CASCADE;
DROP TABLE IF EXISTS booking                CASCADE;
DROP TABLE IF EXISTS slot_availability      CASCADE;
DROP TABLE IF EXISTS slot                   CASCADE;
DROP TABLE IF EXISTS service_variant        CASCADE;
DROP TABLE IF EXISTS service                CASCADE;
DROP TABLE IF EXISTS vehicle                CASCADE;
DROP TABLE IF EXISTS customer               CASCADE;
DROP TABLE IF EXISTS loyalty_tier           CASCADE;
DROP TABLE IF EXISTS role_permission        CASCADE;
DROP TABLE IF EXISTS permission             CASCADE;
DROP TABLE IF EXISTS staff_role             CASCADE;
DROP TABLE IF EXISTS staff                  CASCADE;
DROP TABLE IF EXISTS role                   CASCADE;


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 1: IDENTITY, STAFF & RBAC                                  ║
-- ║  Phân quyền & Định danh nhân sự nội bộ                           ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 1: role (Vai trò hệ thống)
-- Khai báo danh mục các chức vụ, vai trò chính thức trong hệ thống
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE role (
    role_id         INT             PRIMARY KEY,
    role_name       VARCHAR(50)     NOT NULL UNIQUE,
    description     VARCHAR(255)
);

COMMENT ON TABLE  role IS 'Danh mục vai trò hệ thống phục vụ ma trận RBAC phân quyền';
COMMENT ON COLUMN role.role_id     IS 'Mã định danh duy nhất của vai trò';
COMMENT ON COLUMN role.role_name   IS 'Tên vai trò (ROLE_ADMIN, ROLE_CASHIER, ROLE_TECHNICIAN)';
COMMENT ON COLUMN role.description IS 'Mô tả chi tiết ranh giới trách nhiệm của vai trò';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 2: staff (Tài khoản nhân sự nội bộ)
-- Quản lý thông tin tài khoản đăng nhập và trạng thái nhân viên
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE staff (
    staff_id        BIGINT          PRIMARY KEY,
    username        VARCHAR(50)     NOT NULL UNIQUE,
    password_hash   VARCHAR(255)    NOT NULL,
    full_name       VARCHAR(100)    NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT chk_staff_status CHECK (status IN ('ACTIVE', 'INACTIVE'))
);

COMMENT ON TABLE  staff IS 'Tài khoản nhân sự nội bộ hệ thống AutoWash Pro';
COMMENT ON COLUMN staff.staff_id      IS 'Mã định danh duy nhất của nhân viên';
COMMENT ON COLUMN staff.username      IS 'Tên tài khoản đăng nhập độc nhất (VD: khoan_admin)';
COMMENT ON COLUMN staff.password_hash IS 'Chuỗi mật khẩu đã được băm mã hóa BCrypt';
COMMENT ON COLUMN staff.full_name     IS 'Họ và tên đầy đủ của nhân sự';
COMMENT ON COLUMN staff.status        IS 'Trạng thái làm việc (ACTIVE / INACTIVE)';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 3: staff_role (Bảng trung gian STAFF ↔ ROLE | N-N)
-- Một nhân sự có thể nắm giữ nhiều vai trò
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE staff_role (
    staff_id    BIGINT      NOT NULL,
    role_id     INT         NOT NULL,

    PRIMARY KEY (staff_id, role_id),

    CONSTRAINT fk_staffrole_staff
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_staffrole_role
        FOREIGN KEY (role_id) REFERENCES role(role_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

COMMENT ON TABLE staff_role IS 'Bảng trung gian N-N nối Staff và Role';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 4: permission (Quyền hạn chi tiết vi mô)
-- Khai báo các hành động cụ thể cho chốt chặn @PreAuthorize Backend
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE permission (
    permission_id   INT             PRIMARY KEY,
    permission_code VARCHAR(50)     NOT NULL UNIQUE
);

COMMENT ON TABLE  permission IS 'Danh mục quyền hạn vi mô hệ thống';
COMMENT ON COLUMN permission.permission_id   IS 'Mã định danh duy nhất của quyền hạn';
COMMENT ON COLUMN permission.permission_code IS 'Mã chuỗi quyền (UPDATE_TIER, CLOSE_SHIFT, START_WASH_TASK)';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 5: role_permission (Bảng trung gian ROLE ↔ PERMISSION | N-N)
-- Gán tập hợp quyền hạn chi tiết vào từng nhóm vai trò
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE role_permission (
    role_id         INT     NOT NULL,
    permission_id   INT     NOT NULL,

    PRIMARY KEY (role_id, permission_id),

    CONSTRAINT fk_roleperm_role
        FOREIGN KEY (role_id) REFERENCES role(role_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_roleperm_permission
        FOREIGN KEY (permission_id) REFERENCES permission(permission_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

COMMENT ON TABLE role_permission IS 'Bảng trung gian N-N nối Role và Permission';


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 2: MEMBERSHIP & CUSTOMER CORE                              ║
-- ║  Quản lý Khách hàng & Hạng VIP                                   ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 6: loyalty_tier (Cấu hình hạng VIP)
-- Quy tắc phân bậc hạng thành viên & cấu hình đặc quyền
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE loyalty_tier (
    tier_id             INT             PRIMARY KEY,
    tier_name           VARCHAR(20)     NOT NULL UNIQUE,
    min_spend           DECIMAL(12,2)   NOT NULL DEFAULT 0,
    tier_multiplier     DECIMAL(3,2)    NOT NULL DEFAULT 1.00,
    booking_window_days INT             NOT NULL DEFAULT 7,

    CONSTRAINT chk_tier_min_spend    CHECK (min_spend >= 0),
    CONSTRAINT chk_tier_multiplier   CHECK (tier_multiplier >= 1.00),
    CONSTRAINT chk_tier_window       CHECK (booking_window_days > 0)
);

COMMENT ON TABLE  loyalty_tier IS 'Cấu hình phân bậc hạng VIP thành viên Value-Driven Loyalty';
COMMENT ON COLUMN loyalty_tier.tier_id             IS 'Mã định danh duy nhất của cấp hạng';
COMMENT ON COLUMN loyalty_tier.tier_name           IS 'Tên hạng VIP (MEMBER, SILVER, GOLD, PLATINUM)';
COMMENT ON COLUMN loyalty_tier.min_spend           IS 'Ngưỡng chi tiêu tích lũy tối thiểu để thăng hạng';
COMMENT ON COLUMN loyalty_tier.tier_multiplier     IS 'Hệ số nhân tích lũy điểm thưởng (1.0, 1.2, 1.5, 2.0)';
COMMENT ON COLUMN loyalty_tier.booking_window_days IS 'Số ngày mở rộng đặt lịch trước trên App';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 7: customer (Tài khoản Khách hàng)
-- Hồ sơ định danh + 3 chỉ số vàng: Visits, Spend, Points
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE customer (
    customer_id                 BIGINT          PRIMARY KEY,
    phone_number                VARCHAR(15)     NOT NULL UNIQUE,
    full_name                   VARCHAR(100)    NOT NULL,
    password_hash               VARCHAR(255)    NOT NULL,
    visit_count                 INT             NOT NULL DEFAULT 0,
    total_spending              DECIMAL(14,2)   NOT NULL DEFAULT 0.00,
    loyalty_points              INT             NOT NULL DEFAULT 0,
    tier_id                     INT             NOT NULL,
    last_completed_booking_at   TIMESTAMP,

    CONSTRAINT fk_customer_tier
        FOREIGN KEY (tier_id) REFERENCES loyalty_tier(tier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_customer_visit     CHECK (visit_count >= 0),
    CONSTRAINT chk_customer_spending  CHECK (total_spending >= 0),
    CONSTRAINT chk_customer_points    CHECK (loyalty_points >= 0)
);

COMMENT ON TABLE  customer IS 'Tài khoản khách hàng AutoWash Pro với 3 chỉ số vàng tài chính';
COMMENT ON COLUMN customer.customer_id               IS 'Mã định danh duy nhất của khách hàng';
COMMENT ON COLUMN customer.phone_number              IS 'SĐT khách - mã tra cứu nhanh tại quầy check-in';
COMMENT ON COLUMN customer.full_name                 IS 'Họ và tên khách hàng';
COMMENT ON COLUMN customer.password_hash             IS 'Mật khẩu mã hóa phục vụ đăng nhập Mobile App';
COMMENT ON COLUMN customer.visit_count               IS 'Tổng lượt xe ghé thăm dọn rửa thành công (Visits)';
COMMENT ON COLUMN customer.total_spending            IS 'Tổng tiền thực chi lũy kế (Spend)';
COMMENT ON COLUMN customer.loyalty_points            IS 'Số dư ví điểm thưởng khả dụng (Points)';
COMMENT ON COLUMN customer.tier_id                   IS 'FK -> Hạng VIP hiện tại';
COMMENT ON COLUMN customer.last_completed_booking_at IS 'Mốc đơn hoàn thành gần nhất - quét hạ hạng nếu vắng 6 tháng';

CREATE INDEX idx_customer_tier ON customer(tier_id);
CREATE INDEX idx_customer_last_booking ON customer(last_completed_booking_at);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 8: vehicle (Thông tin xe của khách)
-- Gara ảo lưu trữ phương tiện khách hàng
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE vehicle (
    vehicle_id      BIGINT          PRIMARY KEY,
    customer_id     BIGINT          NOT NULL,
    license_plate   VARCHAR(20)     NOT NULL UNIQUE,
    car_type        VARCHAR(20)     NOT NULL,
    is_deleted      BOOLEAN         NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_vehicle_customer
        FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT chk_vehicle_car_type CHECK (car_type IN ('SEDAN', 'SUV', 'TRUCK'))
);

COMMENT ON TABLE  vehicle IS 'Gara ảo quản lý phương tiện của khách hàng';
COMMENT ON COLUMN vehicle.vehicle_id    IS 'Mã định danh duy nhất của phương tiện';
COMMENT ON COLUMN vehicle.customer_id   IS 'FK -> Khách hàng sở hữu (1 khách - N xe)';
COMMENT ON COLUMN vehicle.license_plate IS 'Biển số xe - tra cứu & nhận diện bãi xe';
COMMENT ON COLUMN vehicle.car_type      IS 'Loại dòng xe (SEDAN, SUV, TRUCK) - phục vụ tính giá động';
COMMENT ON COLUMN vehicle.is_deleted    IS 'Cờ xóa mềm khi khách không còn sử dụng xe';

CREATE INDEX idx_vehicle_customer ON vehicle(customer_id);
CREATE INDEX idx_vehicle_plate    ON vehicle(license_plate);


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 3: ADVANCE BOOKING ENGINE                                   ║
-- ║  Đặt lịch hẹn & Quản lý dung lượng tải                          ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 9: slot (Khung giờ hệ thống)
-- Giới hạn năng lực phục vụ tối đa mỗi block tiếng
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE slot (
    slot_id         INT     PRIMARY KEY,
    start_time      TIME    NOT NULL,
    end_time        TIME    NOT NULL,
    max_capacity    INT     NOT NULL,

    CONSTRAINT chk_slot_time     CHECK (end_time > start_time),
    CONSTRAINT chk_slot_capacity CHECK (max_capacity > 0)
);

COMMENT ON TABLE  slot IS 'Khung giờ cố định hệ thống - giới hạn năng lực tiếp nhận xe';
COMMENT ON COLUMN slot.slot_id      IS 'Mã định danh khung giờ';
COMMENT ON COLUMN slot.start_time   IS 'Thời gian bắt đầu mở khung';
COMMENT ON COLUMN slot.end_time     IS 'Thời gian khép lại khung';
COMMENT ON COLUMN slot.max_capacity IS 'Số xe tối đa hệ thống cho phép tiếp nhận trong 1 tiếng';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 10: slot_availability (Quản lý khóa slot tạm thời 10 phút)
-- Quản lý chỗ đang bị khóa tạm thời trong luồng đặt lịch App
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE slot_availability (
    id              BIGINT          PRIMARY KEY,
    slot_id         INT             NOT NULL,
    booking_date    DATE            NOT NULL,
    locked_capacity INT             NOT NULL DEFAULT 0,
    expire_at       TIMESTAMP       NOT NULL,

    CONSTRAINT fk_slotavail_slot
        FOREIGN KEY (slot_id) REFERENCES slot(slot_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT chk_slotavail_locked CHECK (locked_capacity >= 0)
);

COMMENT ON TABLE  slot_availability IS 'Quản lý khóa slot tạm thời 10 phút trong luồng đặt lịch App';
COMMENT ON COLUMN slot_availability.id              IS 'Mã PK tự tăng';
COMMENT ON COLUMN slot_availability.slot_id         IS 'FK -> Khung giờ bị khóa';
COMMENT ON COLUMN slot_availability.booking_date    IS 'Ngày đặt lịch thực tế bãi sau';
COMMENT ON COLUMN slot_availability.locked_capacity IS 'Số chỗ hiện đang bị khóa giữ chỗ tạm thời';
COMMENT ON COLUMN slot_availability.expire_at       IS 'Mốc hết hạn 10 phút - quá giờ tự nhả slot';

CREATE INDEX idx_slotavail_slot_date ON slot_availability(slot_id, booking_date);
CREATE INDEX idx_slotavail_expire    ON slot_availability(expire_at);


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 4: SERVICE CATALOG & DYNAMIC PRICING ENGINE                 ║
-- ║  Danh mục dịch vụ & Hệ số giá động theo dòng xe                  ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 11: service (Danh mục dịch vụ gốc)
-- Gói chính CORE_PACKAGE và tiện ích gia tăng ADDON_SERVICE
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE service (
    service_id      INT             PRIMARY KEY,
    service_name    VARCHAR(100)    NOT NULL,
    item_type       VARCHAR(20)     NOT NULL,
    base_price      DECIMAL(12,2)   NOT NULL,

    CONSTRAINT chk_service_type  CHECK (item_type IN ('CORE_PACKAGE', 'ADDON_SERVICE')),
    CONSTRAINT chk_service_price CHECK (base_price >= 0)
);

COMMENT ON TABLE  service IS 'Danh mục dịch vụ gốc AutoWash Pro';
COMMENT ON COLUMN service.service_id   IS 'Mã PK dịch vụ';
COMMENT ON COLUMN service.service_name IS 'Tên dịch vụ hiển thị (Basic Wash, Tire Shine...)';
COMMENT ON COLUMN service.item_type    IS 'Phân loại (CORE_PACKAGE / ADDON_SERVICE)';
COMMENT ON COLUMN service.base_price   IS 'Giá thô mặc định áp dụng cho dòng Sedan';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 12: service_variant (Biến thể giá động theo dòng xe)
-- Giá thực tế sau thuật toán nhân hệ số phụ thu xe lớn
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE service_variant (
    variant_id          INT             PRIMARY KEY,
    service_id          INT             NOT NULL,
    car_type            VARCHAR(20)     NOT NULL,
    calculated_price    DECIMAL(12,2)   NOT NULL,

    CONSTRAINT fk_variant_service
        FOREIGN KEY (service_id) REFERENCES service(service_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT chk_variant_car_type CHECK (car_type IN ('SEDAN', 'SUV', 'TRUCK')),
    CONSTRAINT chk_variant_price    CHECK (calculated_price >= 0),

    -- Mỗi dịch vụ chỉ có 1 mức giá cho mỗi loại xe
    CONSTRAINT uq_variant_service_cartype UNIQUE (service_id, car_type)
);

COMMENT ON TABLE  service_variant IS 'Biến thể giá động theo dòng xe (SEDAN/SUV/TRUCK)';
COMMENT ON COLUMN service_variant.variant_id       IS 'Mã PK biến thể';
COMMENT ON COLUMN service_variant.service_id       IS 'FK -> Dịch vụ gốc';
COMMENT ON COLUMN service_variant.car_type         IS 'Dòng xe áp dụng (SEDAN, SUV, TRUCK)';
COMMENT ON COLUMN service_variant.calculated_price IS 'Giá cuối cùng sau phụ thu - gốc tính hóa đơn';

CREATE INDEX idx_variant_service ON service_variant(service_id);


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 5: BOOKING CORE & FIELD OPERATIONS                          ║
-- ║  Giao dịch & Vận hành thực địa bãi sau                           ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 13: booking (Hóa đơn đặt lịch tổng)
-- Thực thể trung tâm: đơn hàng, tiền thu, trạng thái vận hành
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE booking (
    booking_id      BIGINT          PRIMARY KEY,
    booking_code    VARCHAR(50)     NOT NULL UNIQUE,
    customer_id     BIGINT          NOT NULL,
    vehicle_id      BIGINT          NOT NULL,
    slot_id         INT             NOT NULL,
    booking_type    VARCHAR(20)     NOT NULL,
    booking_date    DATE            NOT NULL,
    total_amount    DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    final_amount    DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    payment_status  VARCHAR(20)     NOT NULL DEFAULT 'UNPAID',
    booking_status  VARCHAR(20)     NOT NULL DEFAULT 'PENDING_PAYMENT',
    cashier_id      BIGINT,

    CONSTRAINT fk_booking_customer
        FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_booking_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_booking_slot
        FOREIGN KEY (slot_id) REFERENCES slot(slot_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_booking_cashier
        FOREIGN KEY (cashier_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE SET NULL,

    CONSTRAINT chk_booking_type    CHECK (booking_type IN ('APP_BOOKING', 'WALKIN')),
    CONSTRAINT chk_booking_payment CHECK (payment_status IN ('UNPAID', 'PAID')),
    CONSTRAINT chk_booking_status  CHECK (booking_status IN (
        'PENDING_PAYMENT', 'CONFIRMED', 'PROCESSING', 'COMPLETED', 'CANCELED'
    )),
    CONSTRAINT chk_booking_amounts CHECK (
        total_amount >= 0 AND discount_amount >= 0 AND final_amount >= 0
    )
);

COMMENT ON TABLE  booking IS 'Hóa đơn đặt lịch tổng - thực thể trung tâm hệ thống';
COMMENT ON COLUMN booking.booking_id      IS 'Mã số đơn hàng / số hóa đơn tổng ca làm việc';
COMMENT ON COLUMN booking.booking_code    IS 'Mã code sinh QR check-in nhanh tại bãi trước';
COMMENT ON COLUMN booking.customer_id     IS 'FK -> Khách hàng chủ sở hữu đơn';
COMMENT ON COLUMN booking.vehicle_id      IS 'FK -> Phương tiện vào làn dọn rửa';
COMMENT ON COLUMN booking.slot_id         IS 'FK -> Khung giờ đặt hẹn';
COMMENT ON COLUMN booking.booking_type    IS 'Phân luồng check-in (APP_BOOKING / WALKIN)';
COMMENT ON COLUMN booking.booking_date    IS 'Ngày xe đến thực hiện dịch vụ';
COMMENT ON COLUMN booking.total_amount    IS 'Tổng tiền dịch vụ thô sau nhân hệ số dòng xe';
COMMENT ON COLUMN booking.discount_amount IS 'Tiền giảm trừ do đổi điểm hoặc áp Voucher';
COMMENT ON COLUMN booking.final_amount   IS 'Tiền thực thu cuối cùng (gốc trích điểm thưởng)';
COMMENT ON COLUMN booking.payment_status  IS 'Trạng thái dòng tiền (UNPAID / PAID)';
COMMENT ON COLUMN booking.booking_status  IS 'Trạng thái vận hành đơn hàng';
COMMENT ON COLUMN booking.cashier_id      IS 'FK -> Thu ngân quầy tiếp nhận (Nullable)';

CREATE INDEX idx_booking_customer ON booking(customer_id);
CREATE INDEX idx_booking_vehicle  ON booking(vehicle_id);
CREATE INDEX idx_booking_slot     ON booking(slot_id);
CREATE INDEX idx_booking_date     ON booking(booking_date);
CREATE INDEX idx_booking_cashier  ON booking(cashier_id);
CREATE INDEX idx_booking_status   ON booking(booking_status);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 14: booking_item (Chi tiết dịch vụ trong đơn)
-- Danh sách dịch vụ -> đầu vào hiển thị Tablet bãi sau
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE booking_item (
    item_id         BIGINT          PRIMARY KEY,
    booking_id      BIGINT          NOT NULL,
    variant_id      INT             NOT NULL,
    actual_price    DECIMAL(12,2)   NOT NULL,

    CONSTRAINT fk_bookingitem_booking
        FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_bookingitem_variant
        FOREIGN KEY (variant_id) REFERENCES service_variant(variant_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_bookingitem_price CHECK (actual_price >= 0)
);

COMMENT ON TABLE  booking_item IS 'Chi tiết dịch vụ trong đơn hàng - đầu vào Tablet bãi sau';
COMMENT ON COLUMN booking_item.item_id      IS 'Mã PK chi tiết dịch vụ';
COMMENT ON COLUMN booking_item.booking_id   IS 'FK -> Hóa đơn đơn hàng tổng';
COMMENT ON COLUMN booking_item.variant_id   IS 'FK -> Biến thể dịch vụ theo dòng xe';
COMMENT ON COLUMN booking_item.actual_price IS 'Giá chốt thực tế tại thời điểm mua';

CREATE INDEX idx_bookingitem_booking ON booking_item(booking_id);
CREATE INDEX idx_bookingitem_variant ON booking_item(variant_id);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 15: waiting_queue (Hàng đợi kép bãi sau)
-- 2 luồng: App đúng giờ FIFO & Vãng lai ưu tiên VIP
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE waiting_queue (
    queue_id        BIGINT          PRIMARY KEY,
    booking_id      BIGINT          NOT NULL UNIQUE,  -- 1 booking chỉ có 1 vị trí hàng đợi
    queue_type      VARCHAR(20)     NOT NULL,
    queue_position  INT             NOT NULL,
    priority_score  DECIMAL(5,2)    NOT NULL DEFAULT 0.00,

    CONSTRAINT fk_queue_booking
        FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT chk_queue_type CHECK (queue_type IN ('APPOINTMENT_QUEUE', 'WALKIN_PRIORITY_QUEUE')),
    CONSTRAINT chk_queue_position CHECK (queue_position > 0)
);

COMMENT ON TABLE  waiting_queue IS 'Điều phối hàng đợi kép bãi sau (Appointment FIFO + Walk-in Priority)';
COMMENT ON COLUMN waiting_queue.queue_id       IS 'Mã PK hàng đợi';
COMMENT ON COLUMN waiting_queue.booking_id     IS 'FK -> Đơn hàng (UNIQUE - 1:1 với booking)';
COMMENT ON COLUMN waiting_queue.queue_type     IS 'Nhãn hàng đợi (APPOINTMENT_QUEUE / WALKIN_PRIORITY_QUEUE)';
COMMENT ON COLUMN waiting_queue.queue_position IS 'Thứ tự vị trí đứng đợi trong hàng';
COMMENT ON COLUMN waiting_queue.priority_score IS 'Trọng số ưu tiên vãng lai (Hạng VIP + Điểm ví)';

CREATE INDEX idx_queue_type_position ON waiting_queue(queue_type, queue_position);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 16: task_checklist (Lệnh công việc Tablet bãi sau)
-- Đầu việc dọn xe chi tiết cho kỹ thuật viên thực thi
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE task_checklist (
    id              BIGINT          PRIMARY KEY,
    booking_id      BIGINT          NOT NULL,
    technician_id   BIGINT          NOT NULL,
    start_time      TIMESTAMP,
    end_time        TIMESTAMP,
    status          VARCHAR(20)     NOT NULL DEFAULT 'NOT_STARTED',

    CONSTRAINT fk_task_booking
        FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_task_technician
        FOREIGN KEY (technician_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_task_status CHECK (status IN ('NOT_STARTED', 'PROCESSING', 'DONE')),
    CONSTRAINT chk_task_time   CHECK (end_time IS NULL OR end_time >= start_time)
);

COMMENT ON TABLE  task_checklist IS 'Lệnh công việc hiển thị trên Tablet bãi sau cho kỹ thuật viên';
COMMENT ON COLUMN task_checklist.id             IS 'Mã PK lệnh công việc';
COMMENT ON COLUMN task_checklist.booking_id     IS 'FK -> Đơn hàng cần xử lý';
COMMENT ON COLUMN task_checklist.technician_id  IS 'FK -> Kỹ thuật viên bãi sau nhận trách nhiệm';
COMMENT ON COLUMN task_checklist.start_time     IS 'Thời gian bấm Bắt đầu trên Tablet';
COMMENT ON COLUMN task_checklist.end_time       IS 'Thời gian bấm Hoàn thành trên Tablet';
COMMENT ON COLUMN task_checklist.status         IS 'Trạng thái tiến độ (NOT_STARTED / PROCESSING / DONE)';

CREATE INDEX idx_task_booking    ON task_checklist(booking_id);
CREATE INDEX idx_task_technician ON task_checklist(technician_id);
CREATE INDEX idx_task_status     ON task_checklist(status);


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 6: LOYALTY TRANSACTION, FEEDBACK & PROMOTION                ║
-- ║  Ví điểm thưởng & Tiếp thị thông minh                            ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 17: loyalty_transaction (Sổ cái kiểm toán ví điểm - Append-Only)
-- Lưu vết bất biến hành trình tăng/giảm điểm, hủy điểm quá hạn 12T
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE loyalty_transaction (
    loyalty_tx_id       BIGINT          PRIMARY KEY,
    customer_id         BIGINT          NOT NULL,
    booking_id          BIGINT,                         -- Nullable: trống nếu hệ thống tự hủy điểm
    points_changed      INT             NOT NULL,
    transaction_type    VARCHAR(20)     NOT NULL,
    created_at          TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_loyaltytx_customer
        FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT fk_loyaltytx_booking
        FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE SET NULL,

    CONSTRAINT chk_loyaltytx_type CHECK (transaction_type IN ('EARN', 'REDEEM', 'EXPIRY'))
);

COMMENT ON TABLE  loyalty_transaction IS 'Sổ cái kiểm toán ví điểm thưởng (Append-Only immutable)';
COMMENT ON COLUMN loyalty_transaction.loyalty_tx_id    IS 'Mã PK giao dịch điểm';
COMMENT ON COLUMN loyalty_transaction.customer_id      IS 'FK -> Khách hàng sở hữu ví';
COMMENT ON COLUMN loyalty_transaction.booking_id       IS 'FK -> Đơn hàng phát sinh (Nullable nếu EXPIRY)';
COMMENT ON COLUMN loyalty_transaction.points_changed   IS 'Điểm thay đổi (+EARN / -REDEEM / -EXPIRY)';
COMMENT ON COLUMN loyalty_transaction.transaction_type IS 'Loại biến động (EARN / REDEEM / EXPIRY)';
COMMENT ON COLUMN loyalty_transaction.created_at       IS 'Thời gian tạo - mốc đếm ngược hạn 12 tháng';

CREATE INDEX idx_loyaltytx_customer   ON loyalty_transaction(customer_id);
CREATE INDEX idx_loyaltytx_booking    ON loyalty_transaction(booking_id);
CREATE INDEX idx_loyaltytx_created    ON loyalty_transaction(created_at);
CREATE INDEX idx_loyaltytx_type       ON loyalty_transaction(transaction_type);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 18: feedback (Đánh giá chất lượng dịch vụ)
-- Chấm điểm sao + bình luận + nhãn tâm lý AI NLP
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE feedback (
    feedback_id         BIGINT          PRIMARY KEY,
    booking_id          BIGINT          NOT NULL UNIQUE,  -- 1 booking chỉ được đánh giá 1 lần
    customer_id         BIGINT          NOT NULL,
    rating_stars        INT             NOT NULL,
    comments            TEXT,
    sentiment_label     VARCHAR(20),

    CONSTRAINT fk_feedback_booking
        FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_feedback_customer
        FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT chk_feedback_stars     CHECK (rating_stars BETWEEN 1 AND 5),
    CONSTRAINT chk_feedback_sentiment CHECK (
        sentiment_label IS NULL OR sentiment_label IN ('POSITIVE', 'NEUTRAL', 'NEGATIVE')
    )
);

COMMENT ON TABLE  feedback IS 'Đánh giá chất lượng dịch vụ - AI NLP phân tích nhãn tâm lý';
COMMENT ON COLUMN feedback.feedback_id     IS 'Mã PK đánh giá';
COMMENT ON COLUMN feedback.booking_id      IS 'FK -> Đơn hàng (UNIQUE - 1:1 mỗi đơn chỉ 1 đánh giá)';
COMMENT ON COLUMN feedback.customer_id     IS 'FK -> Khách hàng đánh giá';
COMMENT ON COLUMN feedback.rating_stars    IS 'Điểm sao (1-5)';
COMMENT ON COLUMN feedback.comments        IS 'Bình luận chữ viết thô của khách';
COMMENT ON COLUMN feedback.sentiment_label IS 'Nhãn tâm lý AI (POSITIVE / NEUTRAL / NEGATIVE)';

CREATE INDEX idx_feedback_customer ON feedback(customer_id);
CREATE INDEX idx_feedback_sentiment ON feedback(sentiment_label);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 19: promotion (Chiến dịch mã ưu đãi Marketing)
-- Admin thiết lập ưu đãi khoanh vùng theo hạng VIP
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE promotion (
    promotion_id    INT             PRIMARY KEY,
    promo_code      VARCHAR(50)     NOT NULL UNIQUE,
    target_tier_id  INT             NOT NULL,
    discount_value  DECIMAL(12,2)   NOT NULL,

    CONSTRAINT fk_promotion_tier
        FOREIGN KEY (target_tier_id) REFERENCES loyalty_tier(tier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_promotion_discount CHECK (discount_value > 0)
);

COMMENT ON TABLE  promotion IS 'Chiến dịch ưu đãi Marketing khoanh vùng theo hạng VIP';
COMMENT ON COLUMN promotion.promotion_id   IS 'Mã PK chiến dịch ưu đãi';
COMMENT ON COLUMN promotion.promo_code     IS 'Mã ưu đãi (VIPGOLD2026, CHURN_RECOVERY_2026)';
COMMENT ON COLUMN promotion.target_tier_id IS 'FK -> Hạng VIP được phép thụ hưởng';
COMMENT ON COLUMN promotion.discount_value IS 'Số tiền giảm giá tiền mặt';

CREATE INDEX idx_promotion_tier ON promotion(target_tier_id);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 20: customer_promotion (Ví chứa Voucher cá nhân)
-- Kho Voucher trong App khách, AI đẩy ưu đãi kích cầu tự động
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE customer_promotion (
    cp_id           BIGINT      PRIMARY KEY,
    customer_id     BIGINT      NOT NULL,
    promotion_id    INT         NOT NULL,
    is_used         BOOLEAN     NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_custpromo_customer
        FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
        ON UPDATE CASCADE ON DELETE CASCADE,

    CONSTRAINT fk_custpromo_promotion
        FOREIGN KEY (promotion_id) REFERENCES promotion(promotion_id)
        ON UPDATE CASCADE ON DELETE CASCADE
);

COMMENT ON TABLE  customer_promotion IS 'Ví chứa Voucher cá nhân trong App khách hàng';
COMMENT ON COLUMN customer_promotion.cp_id         IS 'Mã PK voucher cá nhân';
COMMENT ON COLUMN customer_promotion.customer_id   IS 'FK -> Khách hàng sở hữu voucher';
COMMENT ON COLUMN customer_promotion.promotion_id  IS 'FK -> Chiến dịch ưu đãi gốc';
COMMENT ON COLUMN customer_promotion.is_used       IS 'Trạng thái sử dụng voucher (TRUE/FALSE)';

CREATE INDEX idx_custpromo_customer  ON customer_promotion(customer_id);
CREATE INDEX idx_custpromo_promotion ON customer_promotion(promotion_id);
CREATE INDEX idx_custpromo_used      ON customer_promotion(is_used);


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  CỤM 7: FINANCIAL CONTROLS & AI ANALYTICS                        ║
-- ║  Đối soát tài chính hỗn hợp & Báo cáo AI                        ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─────────────────────────────────────────────────────────────────────
-- Bảng 21: shift_closure (Chốt két tài chính ca làm việc Thu ngân)
-- Ép Thu ngân đối soát đếm tiền mặt thực tế cuối ca
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE shift_closure (
    shift_id                BIGINT          PRIMARY KEY,
    cashier_id              BIGINT          NOT NULL,
    start_time              TIMESTAMP       NOT NULL,
    end_time                TIMESTAMP,
    system_cash_expected    DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    actual_cash_counted     DECIMAL(12,2),
    discrepancy_amount      DECIMAL(12,2),
    status                  VARCHAR(20)     NOT NULL DEFAULT 'OPEN',

    CONSTRAINT fk_shift_cashier
        FOREIGN KEY (cashier_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_shift_status CHECK (status IN ('OPEN', 'RECONCILED', 'FLAGGED')),
    CONSTRAINT chk_shift_time   CHECK (end_time IS NULL OR end_time >= start_time),
    CONSTRAINT chk_shift_cash   CHECK (system_cash_expected >= 0)
);

COMMENT ON TABLE  shift_closure IS 'Chốt két tài chính ca làm việc Thu ngân quầy';
COMMENT ON COLUMN shift_closure.shift_id             IS 'Mã PK ca trực';
COMMENT ON COLUMN shift_closure.cashier_id           IS 'FK -> Thu ngân trực giữ két tiền mặt';
COMMENT ON COLUMN shift_closure.start_time           IS 'Thời điểm mở két ca trực';
COMMENT ON COLUMN shift_closure.end_time             IS 'Thời điểm đóng bàn giao két';
COMMENT ON COLUMN shift_closure.system_cash_expected IS 'Tiền mặt lý thuyết hệ thống SUM hóa đơn PAID CASH';
COMMENT ON COLUMN shift_closure.actual_cash_counted  IS 'Tiền mặt thực tế thu ngân đếm tay nhập vào';
COMMENT ON COLUMN shift_closure.discrepancy_amount   IS 'Tiền chênh lệch (FLAGGED nếu ≠ 0)';
COMMENT ON COLUMN shift_closure.status               IS 'Trạng thái (OPEN / RECONCILED / FLAGGED)';

CREATE INDEX idx_shift_cashier ON shift_closure(cashier_id);
CREATE INDEX idx_shift_status  ON shift_closure(status);


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 22: financial_ledger (Sổ cái tài chính tổng hợp toàn trạm)
-- Gom tiền cuối ngày từ 3 nguồn: Cash + Online + Loyalty
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE financial_ledger (
    ledger_id           BIGINT          PRIMARY KEY,
    entry_date          DATE            NOT NULL UNIQUE,
    cash_revenue        DECIMAL(14,2)   NOT NULL DEFAULT 0.00,
    online_revenue      DECIMAL(14,2)   NOT NULL DEFAULT 0.00,
    loyalty_redeem_value DECIMAL(12,2)  NOT NULL DEFAULT 0.00,
    total_revenue_day   DECIMAL(14,2)   NOT NULL DEFAULT 0.00,

    CONSTRAINT chk_ledger_amounts CHECK (
        cash_revenue >= 0 AND online_revenue >= 0 AND 
        loyalty_redeem_value >= 0 AND total_revenue_day >= 0
    )
);

COMMENT ON TABLE  financial_ledger IS 'Sổ cái tài chính tổng hợp toàn trạm cuối ngày';
COMMENT ON COLUMN financial_ledger.ledger_id            IS 'Mã PK sổ cái';
COMMENT ON COLUMN financial_ledger.entry_date           IS 'Ngày chốt tổng kết doanh thu (UNIQUE)';
COMMENT ON COLUMN financial_ledger.cash_revenue         IS 'Doanh thu tiền mặt (SUM RECONCILED shifts)';
COMMENT ON COLUMN financial_ledger.online_revenue       IS 'Doanh thu cổng trực tuyến (MoMo/VNPay)';
COMMENT ON COLUMN financial_ledger.loyalty_redeem_value IS 'Giá trị tiền quy đổi điểm thưởng';
COMMENT ON COLUMN financial_ledger.total_revenue_day    IS 'Tổng doanh thu ròng (cash + online + loyalty)';


-- ─────────────────────────────────────────────────────────────────────
-- Bảng 23: ai_analytics_report (Báo cáo thông minh AI doanh nghiệp)
-- AI đọc dữ liệu thô cuối ngày viết lời khuyên chiến lược
-- ─────────────────────────────────────────────────────────────────────
CREATE TABLE ai_analytics_report (
    report_id                   BIGINT      PRIMARY KEY,
    report_date                 DATE        NOT NULL UNIQUE,
    avg_satisfaction_score      DECIMAL(3,2),
    churn_prediction_count      INT         NOT NULL DEFAULT 0,
    ai_business_recommendation  TEXT,

    CONSTRAINT chk_ai_satisfaction CHECK (
        avg_satisfaction_score IS NULL OR 
        (avg_satisfaction_score >= 1.00 AND avg_satisfaction_score <= 5.00)
    ),
    CONSTRAINT chk_ai_churn CHECK (churn_prediction_count >= 0)
);

COMMENT ON TABLE  ai_analytics_report IS 'Báo cáo thông minh AI tổng hợp doanh nghiệp cuối ngày';
COMMENT ON COLUMN ai_analytics_report.report_id                  IS 'Mã PK báo cáo';
COMMENT ON COLUMN ai_analytics_report.report_date                IS 'Ngày kết xuất báo cáo (UNIQUE)';
COMMENT ON COLUMN ai_analytics_report.avg_satisfaction_score     IS 'Điểm hài lòng trung bình toàn trạm (AI quét feedback)';
COMMENT ON COLUMN ai_analytics_report.churn_prediction_count     IS 'Số khách VIP rủi ro bỏ trạm > 75% (RFM model)';
COMMENT ON COLUMN ai_analytics_report.ai_business_recommendation IS 'Văn bản hiến kế chiến lược do AI tự động viết';


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  PHẦN SEED DATA: DỮ LIỆU KHỞI TẠO MẪU                          ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ─── SEED: Roles ─────────────────────────────────────────────────────
INSERT INTO role (role_id, role_name, description) VALUES
    (1, 'ROLE_ADMIN',       'Quản trị viên toàn quyền hệ thống - truy cập tất cả chức năng'),
    (2, 'ROLE_CASHIER',     'Thu ngân bãi trước - tiếp nhận khách, thu tiền mặt, bấm máy và chốt ca'),
    (3, 'ROLE_TECHNICIAN',  'Kỹ thuật viên bãi sau - nhận lệnh Tablet, thực thi dọn rửa xe');

-- ─── SEED: Permissions ──────────────────────────────────────────────
INSERT INTO permission (permission_id, permission_code) VALUES
    (1,  'VIEW_DASHBOARD'),
    (2,  'MANAGE_STAFF'),
    (3,  'MANAGE_SERVICE'),
    (4,  'MANAGE_SLOT'),
    (5,  'UPDATE_TIER'),
    (6,  'VIEW_FINANCIAL_REPORT'),
    (7,  'MANAGE_PROMOTION'),
    (8,  'VIEW_AI_REPORT'),
    (9,  'CHECKIN_CUSTOMER'),
    (10, 'PROCESS_PAYMENT'),
    (11, 'CLOSE_SHIFT'),
    (12, 'VIEW_QUEUE'),
    (13, 'START_WASH_TASK'),
    (14, 'COMPLETE_WASH_TASK'),
    (15, 'VIEW_TASK_CHECKLIST');

-- ─── SEED: Role-Permission Mapping ──────────────────────────────────
-- ADMIN: toàn quyền
INSERT INTO role_permission (role_id, permission_id) VALUES
    (1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 7), (1, 8),
    (1, 9), (1, 10), (1, 11), (1, 12), (1, 13), (1, 14), (1, 15);

-- CASHIER: check-in, thanh toán, chốt ca, xem hàng đợi
INSERT INTO role_permission (role_id, permission_id) VALUES
    (2, 1), (2, 9), (2, 10), (2, 11), (2, 12);

-- TECHNICIAN: xem/bắt đầu/hoàn thành task, xem hàng đợi
INSERT INTO role_permission (role_id, permission_id) VALUES
    (3, 12), (3, 13), (3, 14), (3, 15);

-- ─── SEED: Staff (Mật khẩu mẫu: 'password123' BCrypt hash) ────────
INSERT INTO staff (staff_id, username, password_hash, full_name, status) VALUES
    (1, 'admin_khoan',   '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Nguyễn Văn Khoản',  'ACTIVE'),
    (2, 'cashier_linh',  '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Trần Thị Linh',     'ACTIVE'),
    (3, 'cashier_minh',  '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Lê Văn Minh',       'ACTIVE'),
    (4, 'tech_hung',     '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Phạm Đức Hùng',     'ACTIVE'),
    (5, 'tech_duc',      '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Hoàng Văn Đức',     'ACTIVE'),
    (6, 'tech_an',       '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 'Võ Thanh An',       'INACTIVE');

-- ─── SEED: Staff-Role Mapping ────────────────────────────────────────
INSERT INTO staff_role (staff_id, role_id) VALUES
    (1, 1),   -- admin_khoan  -> ROLE_ADMIN
    (2, 2),   -- cashier_linh -> ROLE_CASHIER
    (3, 2),   -- cashier_minh -> ROLE_CASHIER
    (4, 3),   -- tech_hung    -> ROLE_TECHNICIAN
    (5, 3),   -- tech_duc     -> ROLE_TECHNICIAN
    (6, 3);   -- tech_an      -> ROLE_TECHNICIAN (INACTIVE)

-- ─── SEED: Loyalty Tiers ────────────────────────────────────────────
INSERT INTO loyalty_tier (tier_id, tier_name, min_spend, tier_multiplier, booking_window_days) VALUES
    (1, 'MEMBER',    0.00,           1.00, 7),
    (2, 'SILVER',    2000000.00,     1.20, 10),
    (3, 'GOLD',      5000000.00,     1.50, 12),
    (4, 'PLATINUM',  10000000.00,    2.00, 14);

-- ─── SEED: Slots (Khung giờ hoạt động 7AM - 6PM, mỗi block 1 tiếng) ──
INSERT INTO slot (slot_id, start_time, end_time, max_capacity) VALUES
    (1,  '07:00', '08:00', 6),
    (2,  '08:00', '09:00', 8),
    (3,  '09:00', '10:00', 8),
    (4,  '10:00', '11:00', 8),
    (5,  '11:00', '12:00', 6),
    (6,  '12:00', '13:00', 4),   -- Giờ nghỉ trưa - giảm tải
    (7,  '13:00', '14:00', 6),
    (8,  '14:00', '15:00', 8),
    (9,  '15:00', '16:00', 8),
    (10, '16:00', '17:00', 8),
    (11, '17:00', '18:00', 6);

-- ─── SEED: Services (Danh mục dịch vụ gốc) ─────────────────────────
INSERT INTO service (service_id, service_name, item_type, base_price) VALUES
    (1, 'Basic Wash - Rửa cơ bản',                  'CORE_PACKAGE',   80000.00),
    (2, 'Premium Wash - Rửa cao cấp',               'CORE_PACKAGE',   150000.00),
    (3, 'VIP Full Detailing - Dọn nội ngoại thất',  'CORE_PACKAGE',   350000.00),
    (4, 'Tire Shine - Đánh bóng lốp',               'ADDON_SERVICE',  40000.00),
    (5, 'Interior Vacuum - Hút bụi nội thất',       'ADDON_SERVICE',  50000.00),
    (6, 'Wax Coating - Phủ sáp bảo vệ',            'ADDON_SERVICE',  100000.00),
    (7, 'Air Freshener - Xịt thơm khử mùi',        'ADDON_SERVICE',  30000.00);

-- ─── SEED: Service Variants (Giá động theo dòng xe) ─────────────────
-- Sedan: x1.0 | SUV: x1.2 | TRUCK: x1.5
INSERT INTO service_variant (variant_id, service_id, car_type, calculated_price) VALUES
    -- Basic Wash
    (1,  1, 'SEDAN', 80000.00),
    (2,  1, 'SUV',   96000.00),
    (3,  1, 'TRUCK', 120000.00),
    -- Premium Wash
    (4,  2, 'SEDAN', 150000.00),
    (5,  2, 'SUV',   180000.00),
    (6,  2, 'TRUCK', 225000.00),
    -- VIP Full Detailing
    (7,  3, 'SEDAN', 350000.00),
    (8,  3, 'SUV',   420000.00),
    (9,  3, 'TRUCK', 525000.00),
    -- Tire Shine
    (10, 4, 'SEDAN', 40000.00),
    (11, 4, 'SUV',   48000.00),
    (12, 4, 'TRUCK', 60000.00),
    -- Interior Vacuum
    (13, 5, 'SEDAN', 50000.00),
    (14, 5, 'SUV',   60000.00),
    (15, 5, 'TRUCK', 75000.00),
    -- Wax Coating
    (16, 6, 'SEDAN', 100000.00),
    (17, 6, 'SUV',   120000.00),
    (18, 6, 'TRUCK', 150000.00),
    -- Air Freshener
    (19, 7, 'SEDAN', 30000.00),
    (20, 7, 'SUV',   36000.00),
    (21, 7, 'TRUCK', 45000.00);

-- ─── SEED: Customers ────────────────────────────────────────────────
INSERT INTO customer (customer_id, phone_number, full_name, password_hash, visit_count, total_spending, loyalty_points, tier_id, last_completed_booking_at) VALUES
    (1, '0901234567', 'Nguyễn Thị Hoa',    '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 25, 5500000.00,  1200, 3, '2026-06-10 15:30:00'),
    (2, '0912345678', 'Trần Văn Bình',      '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 12, 2500000.00,  600,  2, '2026-06-08 10:00:00'),
    (3, '0923456789', 'Lê Hoàng Phúc',      '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 50, 12000000.00, 3500, 4, '2026-06-11 17:00:00'),
    (4, '0934567890', 'Phạm Thị Mai Anh',   '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 3,  500000.00,   100,  1, '2026-05-20 09:00:00'),
    (5, '0945678901', 'Hoàng Đức Thắng',    '$2a$12$LJ3m4yS5x0Gx7V4rEZb5aOo6pHl7F5VLvQk8kY2R.gD/iXh6jKmHO', 0,  0.00,        0,    1, NULL);

-- ─── SEED: Vehicles ─────────────────────────────────────────────────
INSERT INTO vehicle (vehicle_id, customer_id, license_plate, car_type, is_deleted) VALUES
    (1, 1, '30A-12345', 'SEDAN', FALSE),
    (2, 1, '30A-67890', 'SUV',   FALSE),
    (3, 2, '29B-11111', 'SEDAN', FALSE),
    (4, 3, '51G-22222', 'TRUCK', FALSE),
    (5, 3, '51G-33333', 'SUV',   FALSE),
    (6, 4, '43A-44444', 'SEDAN', FALSE),
    (7, 5, '36B-55555', 'SUV',   FALSE),
    (8, 1, '30A-99999', 'TRUCK', TRUE);   -- Xe đã xóa mềm

-- ─── SEED: Promotions ───────────────────────────────────────────────
INSERT INTO promotion (promotion_id, promo_code, target_tier_id, discount_value) VALUES
    (1, 'WELCOME2026',         1, 20000.00),
    (2, 'SILVER_REWARD',       2, 30000.00),
    (3, 'VIPGOLD2026',         3, 50000.00),
    (4, 'PLATINUM_EXCLUSIVE',  4, 100000.00),
    (5, 'CHURN_RECOVERY_2026', 2, 40000.00);

-- ─── SEED: Customer Promotions (Ví Voucher) ─────────────────────────
INSERT INTO customer_promotion (cp_id, customer_id, promotion_id, is_used) VALUES
    (1, 1, 3, FALSE),   -- Hoa có voucher GOLD chưa dùng
    (2, 2, 2, TRUE),    -- Bình đã dùng voucher SILVER
    (3, 3, 4, FALSE),   -- Phúc có voucher PLATINUM chưa dùng
    (4, 4, 1, FALSE),   -- Mai Anh có voucher WELCOME chưa dùng
    (5, 2, 5, FALSE);   -- Bình có voucher CHURN_RECOVERY chưa dùng

-- ─── SEED: Sample Bookings ──────────────────────────────────────────
INSERT INTO booking (booking_id, booking_code, customer_id, vehicle_id, slot_id, booking_type, booking_date, total_amount, discount_amount, final_amount, payment_status, booking_status, cashier_id) VALUES
    (1, 'AWP-20260610-001', 1, 1, 3, 'APP_BOOKING', '2026-06-10', 230000.00, 50000.00, 180000.00, 'PAID',   'COMPLETED',       2),
    (2, 'AWP-20260610-002', 2, 3, 4, 'WALKIN',      '2026-06-10', 80000.00,  0.00,     80000.00,  'PAID',   'COMPLETED',       2),
    (3, 'AWP-20260611-001', 3, 4, 2, 'APP_BOOKING', '2026-06-11', 585000.00, 100000.00,485000.00, 'PAID',   'COMPLETED',       3),
    (4, 'AWP-20260612-001', 1, 2, 8, 'APP_BOOKING', '2026-06-12', 276000.00, 0.00,     276000.00, 'PAID',   'PROCESSING',      2),
    (5, 'AWP-20260612-002', 4, 6, 9, 'WALKIN',      '2026-06-12', 80000.00,  20000.00, 60000.00,  'PAID',   'CONFIRMED',       3),
    (6, 'AWP-20260613-001', 3, 5, 3, 'APP_BOOKING', '2026-06-13', 240000.00, 0.00,     240000.00, 'UNPAID', 'PENDING_PAYMENT', NULL);

-- ─── SEED: Booking Items ────────────────────────────────────────────
INSERT INTO booking_item (item_id, booking_id, variant_id, actual_price) VALUES
    -- Booking 1: Sedan Premium Wash + Tire Shine + Air Freshener
    (1, 1, 4,  150000.00),
    (2, 1, 10, 40000.00),
    (3, 1, 19, 30000.00),
    -- Booking 2: Sedan Basic Wash
    (4, 2, 1,  80000.00),
    -- Booking 3: Truck VIP + Wax Coating + Interior Vacuum
    (5, 3, 9,  525000.00),
    (6, 3, 18, 150000.00),
    (7, 3, 15, 75000.00),
    -- Booking 4: SUV Premium Wash + SUV Tire Shine
    (8, 4, 5,  180000.00),
    (9, 4, 11, 48000.00),
    -- Booking 5: Sedan Basic Wash
    (10, 5, 1, 80000.00),
    -- Booking 6: SUV Premium Wash + SUV Interior Vacuum
    (11, 6, 5, 180000.00),
    (12, 6, 14, 60000.00);

-- ─── SEED: Waiting Queue ────────────────────────────────────────────
INSERT INTO waiting_queue (queue_id, booking_id, queue_type, queue_position, priority_score) VALUES
    (1, 4, 'APPOINTMENT_QUEUE',      1, 0.00),
    (2, 5, 'WALKIN_PRIORITY_QUEUE',  1, 1.50);

-- ─── SEED: Task Checklist ───────────────────────────────────────────
INSERT INTO task_checklist (id, booking_id, technician_id, start_time, end_time, status) VALUES
    (1, 1, 4, '2026-06-10 09:05:00', '2026-06-10 09:35:00', 'DONE'),
    (2, 2, 5, '2026-06-10 10:10:00', '2026-06-10 10:30:00', 'DONE'),
    (3, 3, 4, '2026-06-11 08:15:00', '2026-06-11 09:00:00', 'DONE'),
    (4, 4, 5, '2026-06-12 14:05:00', NULL,                  'PROCESSING'),
    (5, 5, 4, NULL,                  NULL,                   'NOT_STARTED');

-- ─── SEED: Loyalty Transactions ─────────────────────────────────────
INSERT INTO loyalty_transaction (loyalty_tx_id, customer_id, booking_id, points_changed, transaction_type, created_at) VALUES
    (1, 1, 1,  270,  'EARN',   '2026-06-10 09:40:00'),   -- 180k x1.5 (GOLD) = 270 pts
    (2, 2, 2,  96,   'EARN',   '2026-06-10 10:35:00'),   -- 80k x1.2 (SILVER) = 96 pts
    (3, 3, 3,  970,  'EARN',   '2026-06-11 09:05:00'),   -- 485k x2.0 (PLATINUM) = 970 pts
    (4, 1, 1,  -200, 'REDEEM', '2026-06-10 09:00:00'),   -- Hoa đổi 200 điểm giảm giá
    (5, 3, 3,  -500, 'REDEEM', '2026-06-11 08:00:00');   -- Phúc đổi 500 điểm giảm giá

-- ─── SEED: Feedback ─────────────────────────────────────────────────
INSERT INTO feedback (feedback_id, booking_id, customer_id, rating_stars, comments, sentiment_label) VALUES
    (1, 1, 1, 5, 'Xe rửa rất sạch, nhân viên nhiệt tình. Sẽ quay lại!',           'POSITIVE'),
    (2, 2, 2, 4, 'Tốt nhưng hơi đợi lâu vào giờ cao điểm.',                       'NEUTRAL'),
    (3, 3, 3, 5, 'Dịch vụ VIP xứng đáng từng đồng tiền. Xe sáng bóng như mới!',  'POSITIVE');

-- ─── SEED: Shift Closure ────────────────────────────────────────────
INSERT INTO shift_closure (shift_id, cashier_id, start_time, end_time, system_cash_expected, actual_cash_counted, discrepancy_amount, status) VALUES
    (1, 2, '2026-06-10 07:00:00', '2026-06-10 14:00:00', 260000.00, 260000.00, 0.00,     'RECONCILED'),
    (2, 3, '2026-06-10 14:00:00', '2026-06-10 18:00:00', 0.00,      0.00,      0.00,     'RECONCILED'),
    (3, 3, '2026-06-11 07:00:00', '2026-06-11 14:00:00', 485000.00, 480000.00, -5000.00, 'FLAGGED'),
    (4, 2, '2026-06-12 07:00:00', NULL,                  336000.00, NULL,       NULL,     'OPEN');

-- ─── SEED: Financial Ledger ─────────────────────────────────────────
INSERT INTO financial_ledger (ledger_id, entry_date, cash_revenue, online_revenue, loyalty_redeem_value, total_revenue_day) VALUES
    (1, '2026-06-10', 260000.00, 0.00,      40000.00,  300000.00),
    (2, '2026-06-11', 485000.00, 0.00,      100000.00, 585000.00);

-- ─── SEED: AI Analytics Report ──────────────────────────────────────
INSERT INTO ai_analytics_report (report_id, report_date, avg_satisfaction_score, churn_prediction_count, ai_business_recommendation) VALUES
    (1, '2026-06-10', 4.50, 1, 
     'Khuyến nghị: Điểm hài lòng trung bình 4.5/5 - Xuất sắc. Phát hiện 1 khách VIP (ID: 4) có dấu hiệu giảm tần suất ghé thăm. Đề xuất kích hoạt chiến dịch CHURN_RECOVERY kèm voucher 40.000đ để giữ chân khách hàng. Slot 12:00-13:00 vẫn dư tải, cân nhắc giảm giá flash sale giờ nghỉ trưa để tối ưu công suất trạm.'),
    (2, '2026-06-11', 5.00, 0,
     'Khuyến nghị: Điểm hài lòng tuyệt đối 5.0/5 - Giữ vững phong độ. Doanh thu tăng 95% so với ngày hôm trước nhờ đơn VIP Detailing. Slot 08:00-09:00 đã đạt 87.5% tải. Đề xuất mở thêm 1 kỹ thuật viên cho khung sáng từ tuần sau.');


-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  PHẦN KIỂM TRA: VERIFY SCHEMA INTEGRITY                          ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- Kiểm tra tổng số bảng đã tạo
SELECT 'TOTAL TABLES CREATED' AS check_type, 
       COUNT(*) AS count
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE';

-- Kiểm tra tổng số ràng buộc khóa ngoại
SELECT 'TOTAL FOREIGN KEYS' AS check_type, 
       COUNT(*) AS count
FROM information_schema.table_constraints 
WHERE table_schema = 'public' 
  AND constraint_type = 'FOREIGN KEY';

-- Kiểm tra tổng số dòng dữ liệu mẫu
SELECT 'TOTAL SEED DATA ROWS' AS check_type,
       (SELECT COUNT(*) FROM role) +
       (SELECT COUNT(*) FROM staff) +
       (SELECT COUNT(*) FROM staff_role) +
       (SELECT COUNT(*) FROM permission) +
       (SELECT COUNT(*) FROM role_permission) +
       (SELECT COUNT(*) FROM loyalty_tier) +
       (SELECT COUNT(*) FROM customer) +
       (SELECT COUNT(*) FROM vehicle) +
       (SELECT COUNT(*) FROM slot) +
       (SELECT COUNT(*) FROM slot_availability) +
       (SELECT COUNT(*) FROM service) +
       (SELECT COUNT(*) FROM service_variant) +
       (SELECT COUNT(*) FROM booking) +
       (SELECT COUNT(*) FROM booking_item) +
       (SELECT COUNT(*) FROM waiting_queue) +
       (SELECT COUNT(*) FROM task_checklist) +
       (SELECT COUNT(*) FROM loyalty_transaction) +
       (SELECT COUNT(*) FROM feedback) +
       (SELECT COUNT(*) FROM promotion) +
       (SELECT COUNT(*) FROM customer_promotion) +
       (SELECT COUNT(*) FROM shift_closure) +
       (SELECT COUNT(*) FROM financial_ledger) +
       (SELECT COUNT(*) FROM ai_analytics_report) AS count;

-- ═══════════════════════════════════════════════════════════════════
-- ✅ HOÀN TẤT TRIỂN KHAI CƠ SỞ DỮ LIỆU AUTOWASH PRO
-- Tổng: 23 bảng | 7 cụm phân hệ | Chuẩn 3NF | Dữ liệu mẫu đầy đủ
-- ═══════════════════════════════════════════════════════════════════
