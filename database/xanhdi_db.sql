-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 12, 2026 at 02:01 PM
-- Server version: 10.4.27-MariaDB
-- PHP Version: 7.4.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `xanhdi_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `cars`
--

CREATE TABLE `cars` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `owner_name` varchar(120) NOT NULL,
  `owner_phone` varchar(20) NOT NULL,
  `name` varchar(150) NOT NULL,
  `license_plate` varchar(25) NOT NULL,
  `province_id` int(11) NOT NULL,
  `province_name` varchar(100) NOT NULL,
  `district_name` varchar(100) NOT NULL,
  `seats` int(11) NOT NULL,
  `transmission` varchar(40) NOT NULL DEFAULT 'Số tự động',
  `fuel_type` varchar(20) NOT NULL,
  `price_per_day` bigint(20) NOT NULL,
  `avg_rating` double NOT NULL DEFAULT 5,
  `trip_count` int(11) NOT NULL DEFAULT 0,
  `thumbnail` varchar(500) NOT NULL,
  `description` text DEFAULT NULL,
  `battery_or_fuel_percent` int(11) NOT NULL DEFAULT 90,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cars`
--

INSERT INTO `cars` (`id`, `owner_id`, `owner_name`, `owner_phone`, `name`, `license_plate`, `province_id`, `province_name`, `district_name`, `seats`, `transmission`, `fuel_type`, `price_per_day`, `avg_rating`, `trip_count`, `thumbnail`, `description`, `battery_or_fuel_percent`, `active`, `created_at`) VALUES
(101, 251, 'Lê Minh Khôi', '0912349001', 'VinFast VF 8 Plus 2025', '51K-888.01', 1, 'TP. Hồ Chí Minh', 'Quận 1', 5, 'AUTO', 'ELECTRIC', 1420000, 5, 28, 'assets/images/cars/car-101-vf8-ext.jpg', 'SUV điện 5 chỗ VinFast VF 8 Plus do chủ xe Lê Minh Khôi quản lý, nội thất da sạch sẽ.', 94, 1, '2026-12-12 19:46:08'),
(102, 252, 'Trần Quốc Huy', '0912349002', 'VinFast VF 9 Eco 2025', '51K-901.02', 1, 'TP. Hồ Chí Minh', 'Quận 7', 7, 'AUTO', 'ELECTRIC', 1780000, 5, 41, 'assets/images/cars/car-102-vf9-ext.jpg', 'SUV điện 7 chỗ VinFast VF 9 Eco do chủ xe Trần Quốc Huy quản lý, rộng rãi cho gia đình.', 90, 1, '2026-12-12 19:46:08'),
(103, 253, 'Nguyễn Hoàng Long', '0912349003', 'Mazda CX-5 2.5 Luxury', '51H-502.03', 1, 'TP. Hồ Chí Minh', 'Quận 3', 5, 'AUTO', 'GASOLINE', 1140000, 4.9, 31, 'assets/images/cars/car-103-cx5-ext.jpg', 'Crossover 5 chỗ Mazda CX-5 do chủ xe Nguyễn Hoàng Long quản lý tại TP.HCM.', 86, 1, '2026-12-12 19:46:08'),
(104, 254, 'Phạm Gia Bảo', '0912349004', 'Toyota Fortuner 2.4 AT 7 chỗ', '51H-702.04', 1, 'TP. Hồ Chí Minh', 'TP. Thủ Đức', 7, 'AUTO', 'GASOLINE', 1240000, 5, 52, 'assets/images/cars/car-104-fortuner-ext.jpg', 'SUV 7 chỗ Toyota Fortuner do chủ xe Phạm Gia Bảo quản lý tại TP.HCM.', 83, 1, '2026-12-12 19:46:08'),
(105, 255, 'Vũ Đức Anh', '0912349005', 'VinFast VF 8 Eco 2025', '30K-802.05', 2, 'Hà Nội', 'Cầu Giấy', 5, 'AUTO', 'ELECTRIC', 1350000, 5, 34, 'assets/images/cars/car-105-vf8-ext.jpg', 'SUV điện 5 chỗ VinFast VF 8 Eco do chủ xe Vũ Đức Anh quản lý tại Hà Nội.', 95, 1, '2026-12-12 19:46:08'),
(106, 251, 'Lê Minh Khôi', '0912349001', 'VinFast VF 6S Plus 2025', '30K-638.06', 2, 'Hà Nội', 'Ba Đình', 5, 'AUTO', 'ELECTRIC', 880000, 4.9, 29, 'assets/images/cars/car-106-vf6-ext.jpg', 'Xe điện 5 chỗ VinFast VF 6S Plus do chủ xe Lê Minh Khôi quản lý, linh hoạt nội đô Hà Nội.', 91, 1, '2026-12-12 19:46:08'),
(107, 252, 'Trần Quốc Huy', '0912349002', 'VinFast VF 9 Eco 2025', '30K-939.07', 2, 'Hà Nội', 'Đống Đa', 7, 'AUTO', 'ELECTRIC', 1760000, 5, 21, 'assets/images/cars/car-107-vf9-ext.jpg', 'SUV điện 7 chỗ VinFast VF 9 Eco do chủ xe Trần Quốc Huy quản lý tại Hà Nội.', 92, 1, '2026-12-12 19:46:08'),
(108, 253, 'Nguyễn Hoàng Long', '0912349003', 'Mazda CX-5 2.0 Premium', '30H-540.08', 2, 'Hà Nội', 'Thanh Xuân', 5, 'AUTO', 'GASOLINE', 1110000, 4.8, 26, 'assets/images/cars/car-108-cx5-ext.jpg', 'Crossover 5 chỗ Mazda CX-5 do chủ xe Nguyễn Hoàng Long quản lý tại Hà Nội.', 86, 1, '2026-12-12 19:46:08'),
(109, 255, 'Vũ Đức Anh', '0912349005', 'VinFast VF 6S Plus 2025', '43A-603.09', 3, 'Đà Nẵng', 'Hải Châu', 5, 'AUTO', 'ELECTRIC', 895000, 5, 31, 'assets/images/cars/car-109-vf6-ext.jpg', 'Xe điện 5 chỗ VinFast VF 6S Plus do chủ xe Vũ Đức Anh quản lý tại Đà Nẵng.', 95, 1, '2026-12-12 19:46:08'),
(110, 254, 'Phạm Gia Bảo', '0912349004', 'VinFast VF 8 Eco 2025', '43A-843.10', 3, 'Đà Nẵng', 'Sơn Trà', 5, 'AUTO', 'ELECTRIC', 1250000, 4.9, 22, 'assets/images/cars/car-110-vf8-ext.jpg', 'SUV điện 5 chỗ VinFast VF 8 Eco do chủ xe Phạm Gia Bảo quản lý tại Đà Nẵng.', 90, 1, '2026-12-12 19:46:08'),
(111, 255, 'Vũ Đức Anh', '0912349005', 'VinFast VF 9 Plus 7 chỗ', '43A-944.11', 3, 'Đà Nẵng', 'Ngũ Hành Sơn', 7, 'AUTO', 'ELECTRIC', 1810000, 5, 17, 'assets/images/cars/car-111-vf9-ext.jpg', 'SUV điện 7 chỗ VinFast VF 9 Plus do chủ xe Vũ Đức Anh quản lý tại Đà Nẵng.', 89, 1, '2026-12-12 19:46:08'),
(112, 251, 'Lê Minh Khôi', '0912349001', 'Toyota Fortuner 2.4 AT 7 chỗ', '43H-746.12', 3, 'Đà Nẵng', 'Cẩm Lệ', 7, 'AUTO', 'GASOLINE', 1240000, 5, 35, 'assets/images/cars/car-112-fortuner-ext.jpg', 'SUV 7 chỗ Toyota Fortuner do chủ xe Lê Minh Khôi quản lý, gầm cao bền bỉ đi miền Trung.', 84, 1, '2026-12-12 19:46:08'),
(113, 252, 'Trần Quốc Huy', '0912349002', 'VinFast VF 6S Eco 2025', '65A-613.13', 4, 'Cần Thơ', 'Ninh Kiều', 5, 'AUTO', 'ELECTRIC', 870000, 4.9, 18, 'assets/images/cars/car-113-vf6-ext.jpg', 'Xe điện 5 chỗ VinFast VF 6S Eco do chủ xe Trần Quốc Huy quản lý tại Cần Thơ.', 92, 1, '2026-12-12 19:46:08'),
(114, 253, 'Nguyễn Hoàng Long', '0912349003', 'VinFast VF 8 Plus 2025', '65A-814.14', 4, 'Cần Thơ', 'Cái Răng', 5, 'AUTO', 'ELECTRIC', 1360000, 5, 21, 'assets/images/cars/car-114-vf8-ext.jpg', 'SUV điện 5 chỗ VinFast VF 8 Plus do chủ xe Nguyễn Hoàng Long quản lý tại Cần Thơ.', 90, 1, '2026-12-12 19:46:08'),
(115, 254, 'Phạm Gia Bảo', '0912349004', 'Mazda CX-5 2.0 Luxury', '65H-515.15', 4, 'Cần Thơ', 'Bình Thủy', 5, 'AUTO', 'GASOLINE', 1090000, 4.9, 25, 'assets/images/cars/car-115-cx5-ext.jpg', 'Crossover 5 chỗ Mazda CX-5 do chủ xe Phạm Gia Bảo quản lý tại Cần Thơ.', 85, 1, '2026-12-12 19:46:08'),
(116, 255, 'Vũ Đức Anh', '0912349005', 'Toyota Fortuner 2.7 AT 7 chỗ', '65H-716.16', 4, 'Cần Thơ', 'Ô Môn', 7, 'AUTO', 'GASOLINE', 1220000, 5, 29, 'assets/images/cars/car-116-fortuner-ext.jpg', 'SUV 7 chỗ Toyota Fortuner do chủ xe Vũ Đức Anh quản lý tại Cần Thơ.', 82, 1, '2026-12-12 19:46:08'),
(117, 255, 'Vũ Đức Anh', '0912349005', 'VinFast VF 6S Eco 2025', '75A-601.17', 5, 'TP. Huế', 'Thuận Hóa', 5, 'AUTO', 'ELECTRIC', 860000, 4.9, 19, 'assets/images/cars/car-117-vf6-ext.jpg', 'Xe điện đô thị 5 chỗ VinFast VF 6S do chủ xe Vũ Đức Anh quản lý tại Huế.', 93, 1, '2026-12-12 19:46:08'),
(118, 251, 'Lê Minh Khôi', '0912349001', 'VinFast VF 8 Eco 2025', '75A-833.18', 5, 'TP. Huế', 'Phú Xuân', 5, 'AUTO', 'ELECTRIC', 1230000, 4.9, 20, 'assets/images/cars/car-118-vf8-ext.jpg', 'SUV điện 5 chỗ VinFast VF 8 Eco do chủ xe Lê Minh Khôi quản lý tại Huế.', 90, 1, '2026-12-12 19:46:08'),
(119, 252, 'Trần Quốc Huy', '0912349002', 'VinFast VF 9 Plus 7 chỗ', '75A-934.19', 5, 'TP. Huế', 'Hương Thủy', 7, 'AUTO', 'ELECTRIC', 1800000, 5, 12, 'assets/images/cars/car-119-vf9-ext.jpg', 'SUV điện 7 chỗ VinFast VF 9 Plus do chủ xe Trần Quốc Huy quản lý tại Huế.', 88, 1, '2026-12-12 19:46:08'),
(120, 253, 'Nguyễn Hoàng Long', '0912349003', 'Mazda CX-5 2.0 Signature', '75H-535.20', 5, 'TP. Huế', 'Thuận Hóa', 5, 'AUTO', 'GASOLINE', 1080000, 4.9, 18, 'assets/images/cars/car-120-cx5-ext.jpg', 'Crossover 5 chỗ Mazda CX-5 do chủ xe Nguyễn Hoàng Long quản lý tại Huế.', 85, 1, '2026-12-12 19:46:08'),
(121, 254, 'Phạm Gia Bảo', '0912349004', 'Toyota Fortuner Legender 7 chỗ', '75H-736.21', 5, 'TP. Huế', 'Phú Vang', 7, 'AUTO', 'GASOLINE', 1220000, 4.9, 25, 'assets/images/cars/car-121-fortuner-ext.jpg', 'SUV 7 chỗ Toyota Fortuner do chủ xe Phạm Gia Bảo quản lý tại Huế.', 82, 1, '2026-12-12 19:46:08');

-- --------------------------------------------------------

--
-- Table structure for table `driver_duty_status`
--

CREATE TABLE `driver_duty_status` (
  `driver_id` int(11) NOT NULL,
  `is_online` tinyint(1) NOT NULL DEFAULT 0,
  `duty_date` date DEFAULT NULL,
  `online_since` datetime DEFAULT NULL,
  `auto_checkout_notice` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `driver_duty_status`
--

INSERT INTO `driver_duty_status` (`driver_id`, `is_online`, `duty_date`, `online_since`, `auto_checkout_notice`, `updated_at`) VALUES
(2, 0, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:52:19'),
(201, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08'),
(202, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08'),
(203, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08'),
(210, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08'),
(220, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08'),
(230, 1, '2026-12-12', '2026-12-12 19:46:08', 0, '2026-12-12 19:46:08');

-- --------------------------------------------------------

--
-- Table structure for table `driver_profiles`
--

CREATE TABLE `driver_profiles` (
  `id` int(11) NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `short_name` varchar(60) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `vehicle_name` varchar(150) NOT NULL,
  `vehicle_class` varchar(20) NOT NULL,
  `seats` int(11) NOT NULL,
  `license_plate` varchar(25) NOT NULL,
  `province_name` varchar(100) NOT NULL,
  `thumbnail` varchar(500) NOT NULL,
  `experience_years` int(11) NOT NULL DEFAULT 1,
  `diligence_score` int(11) NOT NULL DEFAULT 100,
  `avg_rating` double NOT NULL DEFAULT 5,
  `rating_count` int(11) NOT NULL DEFAULT 0,
  `completed_trips` int(11) NOT NULL DEFAULT 0,
  `bio` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `driver_profiles`
--

INSERT INTO `driver_profiles` (`id`, `full_name`, `short_name`, `phone`, `vehicle_name`, `vehicle_class`, `seats`, `license_plate`, `province_name`, `thumbnail`, `experience_years`, `diligence_score`, `avg_rating`, `rating_count`, `completed_trips`, `bio`, `active`) VALUES
(2, 'Trần Văn Hùng', 'Tài xế Hùng', '0902222222', 'VinFast VF 8 Plus 5 chỗ', 'EV_4', 5, '51K-888.10', 'TP. Hồ Chí Minh', 'assets/images/cars/driver-2-vf8-ext.jpg', 6, 100, 5, 48, 48, 'Tài xế lái duy nhất xe VinFast VF 8 Plus 5 chỗ tại TP.HCM.', 1),
(201, 'Nguyễn Đức Minh', 'Tài xế Minh', '0912345001', 'VinFast VF 6S Eco 5 chỗ', 'EV_4', 5, '75A-601.10', 'TP. Huế', 'assets/images/cars/driver-201-vf6-ext.jpg', 5, 100, 4.9, 36, 36, 'Tài xế lái duy nhất xe VinFast VF 6S Eco 5 chỗ tại Huế.', 1),
(202, 'Phạm Quốc Bảo', 'Tài xế Bảo', '0912345002', 'VinFast VF 8 Eco 5 chỗ', 'EV_4', 5, '30K-802.10', 'Hà Nội', 'assets/images/cars/driver-202-vf8-ext.jpg', 7, 100, 5, 54, 54, 'Tài xế lái duy nhất xe VinFast VF 8 Eco 5 chỗ tại Hà Nội.', 1),
(203, 'Lê Quang Dũng', 'Tài xế Dũng', '0912345003', 'VinFast VF 6S Plus 5 chỗ', 'EV_4', 5, '43A-603.10', 'Đà Nẵng', 'assets/images/cars/driver-203-vf6-ext.jpg', 6, 99, 4.9, 42, 42, 'Tài xế lái duy nhất xe VinFast VF 6S Plus 5 chỗ tại Đà Nẵng.', 1),
(210, 'Nguyễn Đức Long', 'Tài xế Long', '0912346001', 'VinFast VF 9 Eco 7 chỗ', 'EV_7', 7, '51K-901.10', 'TP. Hồ Chí Minh', 'assets/images/cars/driver-210-vf9-ext.jpg', 8, 100, 5, 62, 62, 'Tài xế lái duy nhất xe VinFast VF 9 Eco 7 chỗ tại TP.HCM.', 1),
(220, 'Nguyễn Văn Kiên', 'Tài xế Kiên', '0912347001', 'Mazda CX-5 5 chỗ', 'GAS_7', 5, '51H-502.10', 'TP. Hồ Chí Minh', 'assets/images/cars/driver-220-cx5-ext.jpg', 7, 100, 4.9, 52, 52, 'Tài xế lái duy nhất xe Mazda CX-5 5 chỗ tại TP.HCM.', 1),
(230, 'Nguyễn Hữu Toàn', 'Tài xế Toàn', '0935112002', 'Toyota Fortuner 7 chỗ', 'GAS_7', 7, '51H-702.10', 'TP. Hồ Chí Minh', 'assets/images/cars/driver-230-fortuner-ext.jpg', 9, 100, 5, 74, 74, 'Tài xế lái duy nhất xe Toyota Fortuner 7 chỗ tại TP.HCM.', 1);

-- --------------------------------------------------------

--
-- Table structure for table `driver_vehicle_photos`
--

CREATE TABLE `driver_vehicle_photos` (
  `driver_id` int(11) NOT NULL,
  `photo_1` varchar(600) DEFAULT NULL,
  `photo_2` varchar(600) DEFAULT NULL,
  `photo_3` varchar(600) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `driver_vehicle_photos`
--

INSERT INTO `driver_vehicle_photos` (`driver_id`, `photo_1`, `photo_2`, `photo_3`, `updated_at`) VALUES
(2, 'assets/images/cars/driver-2-vf8-ext.jpg', 'assets/images/cars/driver-2-vf8-int.jpg', 'assets/images/cars/driver-2-vf8-int2.jpg', '2026-12-12 12:46:08'),
(201, 'assets/images/cars/driver-201-vf6-ext.jpg', 'assets/images/cars/driver-201-vf6-int.jpg', 'assets/images/cars/driver-201-vf6-int2.jpg', '2026-12-12 12:46:08'),
(202, 'assets/images/cars/driver-202-vf8-ext.jpg', 'assets/images/cars/driver-202-vf8-int.jpg', 'assets/images/cars/driver-202-vf8-int2.jpg', '2026-12-12 12:46:08'),
(203, 'assets/images/cars/driver-203-vf6-ext.jpg', 'assets/images/cars/driver-203-vf6-int.jpg', 'assets/images/cars/driver-203-vf6-int2.jpg', '2026-12-12 12:46:08'),
(210, 'assets/images/cars/driver-210-vf9-ext.jpg', 'assets/images/cars/driver-210-vf9-int.jpg', 'assets/images/cars/driver-210-vf9-int2.jpg', '2026-12-12 12:46:08'),
(220, 'assets/images/cars/driver-220-cx5-ext.jpg', 'assets/images/cars/driver-220-cx5-int.jpg', 'assets/images/cars/driver-220-cx5-int2.jpg', '2026-12-12 12:46:08'),
(230, 'assets/images/cars/driver-230-fortuner-ext.jpg', 'assets/images/cars/driver-230-fortuner-int.jpg', 'assets/images/cars/driver-230-fortuner-int2.jpg', '2026-12-12 12:46:08');

-- --------------------------------------------------------

--
-- Table structure for table `invoices`
--

CREATE TABLE `invoices` (
  `invoice_code` varchar(30) NOT NULL,
  `order_code` varchar(30) NOT NULL,
  `invoice_type` varchar(30) NOT NULL,
  `payment_method` varchar(30) NOT NULL,
  `amount` bigint(20) NOT NULL DEFAULT 0,
  `voucher_code` varchar(30) DEFAULT NULL,
  `voucher_discount` bigint(20) NOT NULL DEFAULT 0,
  `platform_fee` bigint(20) NOT NULL DEFAULT 0,
  `status` varchar(20) NOT NULL DEFAULT 'ISSUED',
  `issued_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `invoices`
--

INSERT INTO `invoices` (`invoice_code`, `order_code`, `invoice_type`, `payment_method`, `amount`, `voucher_code`, `voucher_discount`, `platform_fee`, `status`, `issued_at`) VALUES
('XD-INV-63571000', 'XD-R6337100', 'DEPOSIT_RECEIPT', 'BANK', 1149000, 'BANK100', 100000, 366000, 'PAID', '2026-12-12 19:53:26');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(180) NOT NULL,
  `message` text NOT NULL,
  `target_url` varchar(255) DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `title`, `message`, `target_url`, `is_read`, `created_at`) VALUES
(88, 1, 'Thanh toán ZaloPay thành công #XD-R6337100', 'Đã thanh toán 1,149,000đ qua ZaloPay (Mã GD: 261212000003980).', '/invoice?code=XD-INV-63571000', 0, '2026-12-12 19:53:26'),
(89, 254, 'Đơn thuê mới đã thanh toán #XD-R6337100', 'Khách Nguyễn Minh Khách vừa đặt Toyota Fortuner Legender 7 chỗ (Đặt cọc 30% + Trả nốt khi nhận xe).', '/owner/dashboard', 0, '2026-12-12 19:53:26');

-- --------------------------------------------------------

--
-- Table structure for table `platform_revenue_ledger`
--

CREATE TABLE `platform_revenue_ledger` (
  `id` bigint(20) NOT NULL,
  `order_code` varchar(64) NOT NULL,
  `service_type` varchar(20) NOT NULL,
  `partner_id` int(11) NOT NULL DEFAULT 0,
  `gross_amount` bigint(20) NOT NULL DEFAULT 0,
  `platform_fee` bigint(20) NOT NULL DEFAULT 0,
  `voucher_subsidy` bigint(20) NOT NULL DEFAULT 0,
  `net_revenue` bigint(20) NOT NULL DEFAULT 0,
  `settlement_type` varchar(24) NOT NULL DEFAULT 'ESCROW_24H',
  `settled_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `provinces`
--

CREATE TABLE `provinces` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `region` varchar(30) NOT NULL DEFAULT 'NATIONAL'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `provinces`
--

INSERT INTO `provinces` (`id`, `name`, `region`) VALUES
(1, 'TP. Hồ Chí Minh', 'SOUTH'),
(2, 'Hà Nội', 'NORTH'),
(3, 'Đà Nẵng', 'CENTRAL'),
(4, 'Cần Thơ', 'SOUTH'),
(5, 'TP. Huế', 'CENTRAL');

-- --------------------------------------------------------

--
-- Table structure for table `rental_orders`
--

CREATE TABLE `rental_orders` (
  `order_code` varchar(30) NOT NULL,
  `car_id` int(11) NOT NULL,
  `car_name` varchar(150) NOT NULL,
  `license_plate` varchar(25) NOT NULL,
  `fuel_type` varchar(20) NOT NULL,
  `province_name` varchar(100) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `owner_name` varchar(120) NOT NULL,
  `owner_phone` varchar(20) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `customer_name` varchar(120) NOT NULL,
  `customer_phone` varchar(20) NOT NULL,
  `customer_id_number` varchar(20) DEFAULT NULL,
  `customer_license_no` varchar(30) DEFAULT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `rental_days` int(11) NOT NULL DEFAULT 1,
  `delivery_mode` varchar(30) NOT NULL DEFAULT 'SELF_PICKUP',
  `delivery_address` varchar(255) DEFAULT NULL,
  `payment_plan` varchar(20) NOT NULL DEFAULT 'DEPOSIT',
  `status` varchar(25) NOT NULL DEFAULT 'PENDING_OWNER',
  `base_amount` bigint(20) NOT NULL DEFAULT 0,
  `discount_amount` bigint(20) NOT NULL DEFAULT 0,
  `insurance_amount` bigint(20) NOT NULL DEFAULT 0,
  `delivery_fee` bigint(20) NOT NULL DEFAULT 0,
  `total_amount` bigint(20) NOT NULL DEFAULT 0,
  `deposit_required` bigint(20) NOT NULL DEFAULT 0,
  `paid_amount` bigint(20) NOT NULL DEFAULT 0,
  `remaining_amount` bigint(20) NOT NULL DEFAULT 0,
  `owner_net_amount` bigint(20) NOT NULL DEFAULT 0,
  `voucher_code` varchar(30) DEFAULT NULL,
  `voucher_discount` bigint(20) NOT NULL DEFAULT 0,
  `platform_fee` bigint(20) NOT NULL DEFAULT 0,
  `payment_channel` varchar(30) DEFAULT NULL,
  `settled_to_owner` tinyint(1) NOT NULL DEFAULT 0,
  `cancelled_by` varchar(20) DEFAULT NULL,
  `cancel_reason` varchar(255) DEFAULT NULL,
  `refund_status` varchar(20) NOT NULL DEFAULT 'NONE',
  `refund_destination` varchar(20) NOT NULL DEFAULT 'WALLET',
  `refund_amount` bigint(20) NOT NULL DEFAULT 0,
  `refund_eta` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `rental_orders`
--

INSERT INTO `rental_orders` (`order_code`, `car_id`, `car_name`, `license_plate`, `fuel_type`, `province_name`, `owner_id`, `owner_name`, `owner_phone`, `customer_id`, `customer_name`, `customer_phone`, `customer_id_number`, `customer_license_no`, `start_time`, `end_time`, `rental_days`, `delivery_mode`, `delivery_address`, `payment_plan`, `status`, `base_amount`, `discount_amount`, `insurance_amount`, `delivery_fee`, `total_amount`, `deposit_required`, `paid_amount`, `remaining_amount`, `owner_net_amount`, `voucher_code`, `voucher_discount`, `platform_fee`, `payment_channel`, `settled_to_owner`, `cancelled_by`, `cancel_reason`, `refund_status`, `refund_destination`, `refund_amount`, `refund_eta`, `created_at`) VALUES
('XD-R6337100', 121, 'Toyota Fortuner Legender 7 chỗ', '75H-736.21', 'GASOLINE', 'TP. Huế', 254, 'Phạm Gia Bảo', '0912349004', 1, 'Nguyễn Minh Khách', '0901111111', 'Đã xác thực', 'Đã xác thực', '2026-12-12 22:00:00', '2026-12-15 22:00:00', 3, 'SELF_PICKUP', 'Phú Vang, TP. Huế', 'DEPOSIT', 'PENDING_OWNER', 3660000, 0, 270000, 0, 3830000, 1149000, 1149000, 2681000, 3294000, 'BANK100', 100000, 366000, 'BANK', 0, NULL, NULL, 'NONE', 'WALLET', 0, NULL, '2026-12-12 19:53:26');

-- --------------------------------------------------------

--
-- Table structure for table `ride_bookings`
--

CREATE TABLE `ride_bookings` (
  `ride_code` varchar(30) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `customer_name` varchar(120) NOT NULL,
  `customer_phone` varchar(20) NOT NULL,
  `driver_id` int(11) NOT NULL,
  `driver_short_name` varchar(60) NOT NULL,
  `driver_name` varchar(120) NOT NULL,
  `driver_phone` varchar(20) NOT NULL,
  `driver_vehicle_name` varchar(150) NOT NULL,
  `driver_license_plate` varchar(25) NOT NULL,
  `driver_masked_plate` varchar(25) NOT NULL,
  `trip_type` varchar(20) NOT NULL DEFAULT 'ONE_WAY',
  `vehicle_class` varchar(20) NOT NULL,
  `province_name` varchar(100) NOT NULL,
  `pickup_address` varchar(255) NOT NULL,
  `dropoff_address` varchar(255) NOT NULL,
  `distance_km` int(11) NOT NULL DEFAULT 10,
  `pickup_time` datetime NOT NULL,
  `estimated_end_time` datetime DEFAULT NULL,
  `buffer_end_time` datetime DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `payment_method` varchar(20) NOT NULL DEFAULT 'CASH',
  `paid_online` tinyint(1) NOT NULL DEFAULT 0,
  `voucher_code` varchar(30) DEFAULT NULL,
  `voucher_discount` bigint(20) NOT NULL DEFAULT 0,
  `base_fare` bigint(20) NOT NULL DEFAULT 0,
  `ev_discount` bigint(20) NOT NULL DEFAULT 0,
  `total_fare` bigint(20) NOT NULL DEFAULT 0,
  `platform_fee` bigint(20) NOT NULL DEFAULT 0,
  `driver_net_amount` bigint(20) NOT NULL DEFAULT 0,
  `status` varchar(25) NOT NULL DEFAULT 'PENDING_DRIVER',
  `settled_to_driver` tinyint(1) NOT NULL DEFAULT 0,
  `cancelled_by` varchar(20) DEFAULT NULL,
  `cancel_reason` varchar(255) DEFAULT NULL,
  `refund_status` varchar(20) NOT NULL DEFAULT 'NONE',
  `refund_destination` varchar(20) NOT NULL DEFAULT 'WALLET',
  `refund_amount` bigint(20) NOT NULL DEFAULT 0,
  `refund_eta` datetime DEFAULT NULL,
  `rated` tinyint(1) NOT NULL DEFAULT 0,
  `rating_stars` int(11) DEFAULT NULL,
  `rating_comment` varchar(500) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `support_messages`
--

CREATE TABLE `support_messages` (
  `id` bigint(20) NOT NULL,
  `ticket_code` varchar(30) NOT NULL,
  `sender_role` varchar(20) NOT NULL,
  `sender_name` varchar(120) NOT NULL,
  `message` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `support_tickets`
--

CREATE TABLE `support_tickets` (
  `ticket_code` varchar(30) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `customer_name` varchar(120) DEFAULT NULL,
  `customer_phone` varchar(20) DEFAULT NULL,
  `assigned_staff_id` int(11) DEFAULT NULL,
  `assigned_staff_code` varchar(30) DEFAULT NULL,
  `assigned_staff_name` varchar(120) DEFAULT NULL,
  `reference_code` varchar(30) DEFAULT NULL,
  `category` varchar(40) NOT NULL,
  `subject` varchar(180) NOT NULL,
  `content` text NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'OPEN',
  `staff_reply` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `staff_code` varchar(30) DEFAULT NULL,
  `full_name` varchar(120) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(120) DEFAULT NULL,
  `password_hash` varchar(128) NOT NULL,
  `role` varchar(20) NOT NULL DEFAULT 'CUSTOMER',
  `approval_status` varchar(25) NOT NULL DEFAULT 'APPROVED',
  `is_online` tinyint(1) NOT NULL DEFAULT 1,
  `phone_verified` tinyint(1) NOT NULL DEFAULT 0,
  `id_number` varchar(20) DEFAULT NULL,
  `license_number` varchar(30) DEFAULT NULL,
  `license_class` varchar(10) DEFAULT NULL,
  `license_expiry` varchar(20) DEFAULT NULL,
  `license_status` varchar(25) NOT NULL DEFAULT 'UNVERIFIED',
  `operating_area` varchar(120) DEFAULT NULL,
  `vehicle_info` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `staff_code`, `full_name`, `phone`, `email`, `password_hash`, `role`, `approval_status`, `is_online`, `phone_verified`, `id_number`, `license_number`, `license_class`, `license_expiry`, `license_status`, `operating_area`, `vehicle_info`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Nguyễn Minh Khách', '0901111111', 'khach@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'CUSTOMER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(2, 'TX002', 'Trần Văn Hùng', '0902222222', 'taixe@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(201, 'TX201', 'Nguyễn Đức Minh', '0912345001', 'minh.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(202, 'TX202', 'Phạm Quốc Bảo', '0912345002', 'bao.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(203, 'TX203', 'Lê Quang Dũng', '0912345003', 'dung.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(210, 'TX210', 'Nguyễn Đức Long', '0912346001', 'long.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(220, 'TX220', 'Nguyễn Văn Kiên', '0912347001', 'kien.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(230, 'TX230', 'Nguyễn Hữu Toàn', '0935112002', 'toan.tx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'DRIVER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(251, 'CX251', 'Lê Minh Khôi', '0912349001', 'khoi.cx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'OWNER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(252, 'CX252', 'Trần Quốc Huy', '0912349002', 'quochuy.cx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'OWNER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(253, 'CX253', 'Nguyễn Hoàng Long', '0912349003', 'hoanglong.cx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'OWNER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(254, 'CX254', 'Phạm Gia Bảo', '0912349004', 'giabao.cx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'OWNER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41'),
(255, 'CX255', 'Vũ Đức Anh', '0912349005', 'ducanh.cx@xanhdi.vn', 'b011c56fe41bec1fc40bba75434fb39281970496f8df2e03dd5321983b8ac2ef', 'OWNER', 'APPROVED', 1, 1, NULL, NULL, NULL, NULL, 'VERIFIED', NULL, NULL, '2026-12-12 19:46:08', '2026-12-12 19:50:41');

-- --------------------------------------------------------

--
-- Table structure for table `user_withdraw_accounts`
--

CREATE TABLE `user_withdraw_accounts` (
  `user_id` int(11) NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_holder` varchar(120) NOT NULL,
  `account_number` varchar(40) NOT NULL,
  `withdraw_pin_hash` varchar(128) NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `vouchers`
--

CREATE TABLE `vouchers` (
  `code` varchar(30) NOT NULL,
  `title` varchar(150) NOT NULL,
  `payment_channel` varchar(20) NOT NULL,
  `discount_type` varchar(20) NOT NULL,
  `discount_value` bigint(20) NOT NULL,
  `max_discount` bigint(20) NOT NULL DEFAULT 0,
  `min_order_amount` bigint(20) NOT NULL DEFAULT 0,
  `description` varchar(255) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `vouchers`
--

INSERT INTO `vouchers` (`code`, `title`, `payment_channel`, `discount_type`, `discount_value`, `max_discount`, `min_order_amount`, `description`, `active`) VALUES
('BANK100', 'Giảm 100.000đ chuyển khoản Ngân hàng', 'BANK', 'FIXED', 100000, 100000, 1000000, 'Áp dụng cho đơn từ 1.000.000đ khi chuyển khoản Ngân hàng / VietQR', 1),
('VIETQR30', 'Giảm 30.000đ thanh toán VietQR', 'BANK', 'FIXED', 30000, 30000, 150000, 'Áp dụng cho đơn từ 150.000đ khi thanh toán qua VietQR', 1),
('VIXANH10', 'Giảm 10% tối đa 200.000đ qua Ví XanhDi', 'WALLET', 'PERCENT', 10, 200000, 300000, 'Ưu đãi 10% (tối đa 200.000đ) cho đơn từ 300.000đ qua Ví XanhDi', 1),
('VIXANH50', 'Giảm 50.000đ thanh toán Ví XanhDi', 'WALLET', 'FIXED', 50000, 50000, 500000, 'Áp dụng cho đơn từ 500.000đ khi thanh toán qua Ví XanhDi', 1);

-- --------------------------------------------------------

--
-- Table structure for table `wallets`
--

CREATE TABLE `wallets` (
  `user_id` int(11) NOT NULL,
  `available_balance` bigint(20) NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wallets`
--

INSERT INTO `wallets` (`user_id`, `available_balance`, `updated_at`) VALUES
(1, 2000000, '2026-12-12 19:46:08'),
(2, 2000000, '2026-12-12 19:46:08'),
(201, 2000000, '2026-12-12 19:46:08'),
(202, 2000000, '2026-12-12 19:46:08'),
(203, 2000000, '2026-12-12 19:46:08'),
(210, 2000000, '2026-12-12 19:46:08'),
(220, 2000000, '2026-12-12 19:46:08'),
(230, 2000000, '2026-12-12 19:46:08'),
(251, 2000000, '2026-12-12 19:46:08'),
(252, 2000000, '2026-12-12 19:46:08'),
(253, 2000000, '2026-12-12 19:46:08'),
(254, 2000000, '2026-12-12 19:46:08'),
(255, 2000000, '2026-12-12 19:46:08');

-- --------------------------------------------------------

--
-- Table structure for table `wallet_escrow_holds`
--

CREATE TABLE `wallet_escrow_holds` (
  `hold_id` varchar(30) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `order_code` varchar(30) NOT NULL,
  `amount` bigint(20) NOT NULL DEFAULT 0,
  `status` varchar(25) NOT NULL DEFAULT 'TRIP_IN_PROGRESS',
  `unlock_at` datetime DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wallet_escrow_holds`
--

INSERT INTO `wallet_escrow_holds` (`hold_id`, `owner_id`, `order_code`, `amount`, `status`, `unlock_at`, `description`, `created_at`) VALUES
('HOLD-1797080006339-100', 254, 'XD-R6337100', 1149000, 'TRIP_IN_PROGRESS', NULL, 'Tạm giữ tiền đơn #XD-R6337100 (chờ hoàn tất chuyến & khóa 24h)', '2026-12-12 19:53:26');

-- --------------------------------------------------------

--
-- Table structure for table `wallet_transactions`
--

CREATE TABLE `wallet_transactions` (
  `tx_code` varchar(30) NOT NULL,
  `user_id` int(11) NOT NULL,
  `type` varchar(25) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `balance_after` bigint(20) NOT NULL,
  `order_code` varchar(30) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `wallet_transactions`
--

INSERT INTO `wallet_transactions` (`tx_code`, `user_id`, `type`, `amount`, `balance_after`, `order_code`, `description`, `created_at`) VALUES
('TX-1797080006343-1000', 254, 'ESCROW_IN', 1149000, 2000000, 'XD-R6337100', 'Tạm giữ tiền đơn #XD-R6337100 (chờ hoàn tất chuyến & khóa 24h)', '2026-12-12 19:53:26');

-- --------------------------------------------------------

--
-- Table structure for table `wallet_withdrawal_requests`
--

CREATE TABLE `wallet_withdrawal_requests` (
  `id` bigint(20) NOT NULL,
  `req_code` varchar(40) NOT NULL,
  `user_id` int(11) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_holder` varchar(120) NOT NULL,
  `account_number` varchar(40) NOT NULL,
  `status` varchar(24) NOT NULL DEFAULT 'PENDING_APPROVAL',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `processed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `zalopay_transactions`
--

CREATE TABLE `zalopay_transactions` (
  `id` bigint(20) NOT NULL,
  `app_trans_id` varchar(64) NOT NULL,
  `zp_trans_token` varchar(128) DEFAULT NULL,
  `zp_trans_id` varchar(64) DEFAULT NULL,
  `user_id` int(11) NOT NULL,
  `biz_type` varchar(20) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `description` varchar(255) NOT NULL,
  `order_url` text DEFAULT NULL,
  `qr_code` text DEFAULT NULL,
  `status` varchar(24) NOT NULL DEFAULT 'PENDING',
  `return_code` int(11) DEFAULT NULL,
  `return_message` varchar(255) DEFAULT NULL,
  `car_id` int(11) DEFAULT NULL,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime DEFAULT NULL,
  `payment_plan` varchar(20) DEFAULT NULL,
  `delivery_mode` varchar(30) DEFAULT NULL,
  `delivery_address` varchar(255) DEFAULT NULL,
  `voucher_code` varchar(50) DEFAULT NULL,
  `voucher_discount` bigint(20) NOT NULL DEFAULT 0,
  `return_to` varchar(50) DEFAULT NULL,
  `driver_id` int(11) DEFAULT NULL,
  `trip_type` varchar(20) DEFAULT NULL,
  `pickup_address` varchar(255) DEFAULT NULL,
  `dropoff_address` varchar(255) DEFAULT NULL,
  `distance_km` int(11) DEFAULT NULL,
  `ride_note` varchar(255) DEFAULT NULL,
  `business_ref` varchar(64) DEFAULT NULL,
  `redirect_url` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `paid_at` datetime DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `zalopay_transactions`
--

INSERT INTO `zalopay_transactions` (`id`, `app_trans_id`, `zp_trans_token`, `zp_trans_id`, `user_id`, `biz_type`, `amount`, `description`, `order_url`, `qr_code`, `status`, `return_code`, `return_message`, `car_id`, `start_time`, `end_time`, `payment_plan`, `delivery_mode`, `delivery_address`, `voucher_code`, `voucher_discount`, `return_to`, `driver_id`, `trip_type`, `pickup_address`, `dropoff_address`, `distance_km`, `ride_note`, `business_ref`, `redirect_url`, `created_at`, `paid_at`, `completed_at`) VALUES
(1, '261212_156109', 'ACJ0v0SVCGCaoy14DMLM83PQ', '261212000003980', 1, 'CHECKOUT', 1149000, 'Dat coc 30% 75H-736.21 - XanhDi', 'https://qcgateway.zalopay.vn/openinapp?order=eyJ6cHRyYW5zdG9rZW4iOiJBQ0owdjBTVkNHQ2FveTE0RE1MTTgzUFEiLCJhcHBpZCI6MjU1NH0=', '', 'COMPLETED', 1, 'Giao dịch thành công', 121, '2026-12-12 22:00:00', '2026-12-15 22:00:00', 'DEPOSIT', 'SELF_PICKUP', '', 'BANK100', 100000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'XD-R6337100', '/datvathuexe/invoice?code=XD-INV-63571000&created=1', '2026-12-12 12:53:12', '2026-12-12 19:53:24', '2026-12-12 19:53:26');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `cars`
--
ALTER TABLE `cars`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `license_plate` (`license_plate`),
  ADD KEY `fk_cars_owner` (`owner_id`),
  ADD KEY `fk_cars_province` (`province_id`);

--
-- Indexes for table `driver_duty_status`
--
ALTER TABLE `driver_duty_status`
  ADD PRIMARY KEY (`driver_id`);

--
-- Indexes for table `driver_profiles`
--
ALTER TABLE `driver_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_driver_profiles_license_plate` (`license_plate`);

--
-- Indexes for table `driver_vehicle_photos`
--
ALTER TABLE `driver_vehicle_photos`
  ADD PRIMARY KEY (`driver_id`);

--
-- Indexes for table `invoices`
--
ALTER TABLE `invoices`
  ADD PRIMARY KEY (`invoice_code`),
  ADD KEY `fk_invoices_order` (`order_code`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_notifications_user` (`user_id`);

--
-- Indexes for table `platform_revenue_ledger`
--
ALTER TABLE `platform_revenue_ledger`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `order_code` (`order_code`),
  ADD KEY `idx_prl_settled` (`settled_at`),
  ADD KEY `idx_prl_service` (`service_type`);

--
-- Indexes for table `provinces`
--
ALTER TABLE `provinces`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `rental_orders`
--
ALTER TABLE `rental_orders`
  ADD PRIMARY KEY (`order_code`),
  ADD KEY `fk_rental_orders_car` (`car_id`),
  ADD KEY `fk_rental_orders_owner` (`owner_id`),
  ADD KEY `fk_rental_orders_customer` (`customer_id`);

--
-- Indexes for table `ride_bookings`
--
ALTER TABLE `ride_bookings`
  ADD PRIMARY KEY (`ride_code`),
  ADD KEY `fk_ride_bookings_customer` (`customer_id`),
  ADD KEY `fk_ride_bookings_driver` (`driver_id`);

--
-- Indexes for table `support_messages`
--
ALTER TABLE `support_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_support_msg_ticket` (`ticket_code`);

--
-- Indexes for table `support_tickets`
--
ALTER TABLE `support_tickets`
  ADD PRIMARY KEY (`ticket_code`),
  ADD KEY `fk_tickets_user` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `phone` (`phone`),
  ADD UNIQUE KEY `staff_code` (`staff_code`);

--
-- Indexes for table `user_withdraw_accounts`
--
ALTER TABLE `user_withdraw_accounts`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `vouchers`
--
ALTER TABLE `vouchers`
  ADD PRIMARY KEY (`code`);

--
-- Indexes for table `wallets`
--
ALTER TABLE `wallets`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `wallet_escrow_holds`
--
ALTER TABLE `wallet_escrow_holds`
  ADD PRIMARY KEY (`hold_id`),
  ADD KEY `fk_escrow_owner` (`owner_id`);

--
-- Indexes for table `wallet_transactions`
--
ALTER TABLE `wallet_transactions`
  ADD PRIMARY KEY (`tx_code`),
  ADD KEY `fk_wallet_tx_user` (`user_id`);

--
-- Indexes for table `wallet_withdrawal_requests`
--
ALTER TABLE `wallet_withdrawal_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `req_code` (`req_code`),
  ADD KEY `idx_wwr_user_status` (`user_id`,`status`);

--
-- Indexes for table `zalopay_transactions`
--
ALTER TABLE `zalopay_transactions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `app_trans_id` (`app_trans_id`),
  ADD KEY `idx_zlp_user_status` (`user_id`,`status`),
  ADD KEY `idx_zlp_trans` (`app_trans_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `cars`
--
ALTER TABLE `cars`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=147;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=90;

--
-- AUTO_INCREMENT for table `platform_revenue_ledger`
--
ALTER TABLE `platform_revenue_ledger`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `provinces`
--
ALTER TABLE `provinces`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `support_messages`
--
ALTER TABLE `support_messages`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=256;

--
-- AUTO_INCREMENT for table `wallet_withdrawal_requests`
--
ALTER TABLE `wallet_withdrawal_requests`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `zalopay_transactions`
--
ALTER TABLE `zalopay_transactions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `cars`
--
ALTER TABLE `cars`
  ADD CONSTRAINT `fk_cars_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_cars_province` FOREIGN KEY (`province_id`) REFERENCES `provinces` (`id`);

--
-- Constraints for table `driver_profiles`
--
ALTER TABLE `driver_profiles`
  ADD CONSTRAINT `fk_driver_profiles_user` FOREIGN KEY (`id`) REFERENCES `users` (`id`);

--
-- Constraints for table `invoices`
--
ALTER TABLE `invoices`
  ADD CONSTRAINT `fk_invoices_order` FOREIGN KEY (`order_code`) REFERENCES `rental_orders` (`order_code`) ON DELETE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `rental_orders`
--
ALTER TABLE `rental_orders`
  ADD CONSTRAINT `fk_rental_orders_car` FOREIGN KEY (`car_id`) REFERENCES `cars` (`id`),
  ADD CONSTRAINT `fk_rental_orders_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_rental_orders_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `ride_bookings`
--
ALTER TABLE `ride_bookings`
  ADD CONSTRAINT `fk_ride_bookings_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_ride_bookings_driver` FOREIGN KEY (`driver_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `support_messages`
--
ALTER TABLE `support_messages`
  ADD CONSTRAINT `fk_support_msg_ticket` FOREIGN KEY (`ticket_code`) REFERENCES `support_tickets` (`ticket_code`) ON DELETE CASCADE;

--
-- Constraints for table `support_tickets`
--
ALTER TABLE `support_tickets`
  ADD CONSTRAINT `fk_tickets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `wallets`
--
ALTER TABLE `wallets`
  ADD CONSTRAINT `fk_wallets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `wallet_escrow_holds`
--
ALTER TABLE `wallet_escrow_holds`
  ADD CONSTRAINT `fk_escrow_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `wallet_transactions`
--
ALTER TABLE `wallet_transactions`
  ADD CONSTRAINT `fk_wallet_tx_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
