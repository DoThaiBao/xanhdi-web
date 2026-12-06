-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 06, 2026 at 06:27 PM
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
(1, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 8 Plus', '51K-868.68', 1, 'TP. Hồ Chí Minh', 'Quận 7', 5, 'Số tự động', 'ELECTRIC', 1250000, 4.9, 128, 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 'SUV điện 5 chỗ cao cấp, hỗ trợ lái thông minh, sạc pin >= 90%, giảm 15% EV.', 92, 1, '2026-12-06 23:05:56'),
(2, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 6S Eco', '75A-224.89', 5, 'TP. Huế', 'Thuận Hóa', 5, 'Số tự động', 'ELECTRIC', 790000, 4.9, 64, 'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80', 'Gọn gàng chạy phố Huế và đèo Hải Vân, tiết kiệm năng lượng, giảm 15% EV.', 90, 1, '2026-12-06 23:05:56'),
(3, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 8 Eco', '30K-701.15', 2, 'Hà Nội', 'Cầu Giấy', 5, 'Số tự động', 'ELECTRIC', 1120000, 4.8, 102, 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80', 'Xe điện 5 chỗ rộng rãi đi nội thành Hà Nội & nghỉ dưỡng cuối tuần, giảm 15% EV.', 88, 1, '2026-12-06 23:05:56'),
(4, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'BYD Atto 3 Dynamic', '43A-619.40', 3, 'Đà Nẵng', 'Hải Châu', 5, 'Số tự động', 'ELECTRIC', 950000, 4.9, 77, 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 'SUV điện 5 chỗ thiết kế thể thao, màn hình xoay thông minh, giảm 15% EV.', 94, 1, '2026-12-06 23:05:56'),
(5, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 6 Plus', '65A-318.22', 4, 'Cần Thơ', 'Ninh Kiều', 5, 'Số tự động', 'ELECTRIC', 830000, 4.8, 53, 'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80', 'Xe điện 5 chỗ êm ái khám phá miền Tây, điều hòa mát sâu, giảm 15% EV.', 91, 1, '2026-12-06 23:05:56'),
(6, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Hyundai Ioniq 5', '51K-942.71', 1, 'TP. Hồ Chí Minh', 'Thủ Đức', 5, 'Số tự động', 'ELECTRIC', 1450000, 5, 89, 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 'Xe điện 5 chỗ sạc siêu nhanh, không gian cabin phẳng rộng rãi, giảm 15% EV.', 96, 1, '2026-12-06 23:05:56'),
(7, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 7S', '30K-882.50', 2, 'Hà Nội', 'Tây Hồ', 5, 'Số tự động', 'ELECTRIC', 1050000, 4.9, 68, 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80', 'Kiểu dáng crossover điện 5 chỗ cá tính, vận hành bốc và mượt, giảm 15% EV.', 89, 1, '2026-12-06 23:05:56'),
(8, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 8 Lux', '43A-830.19', 3, 'Đà Nẵng', 'Sơn Trà', 5, 'Số tự động', 'ELECTRIC', 1320000, 4.9, 95, 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 'Bản Lux ghế da sang trọng, phù hợp đi biển & công tác Đà Nẵng, giảm 15% EV.', 93, 1, '2026-12-06 23:05:56'),
(9, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'BYD Sealion 6 DM-i', '75A-412.66', 5, 'TP. Huế', 'Phú Xuân', 5, 'Số tự động', 'ELECTRIC', 1180000, 4.8, 46, 'https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80', 'Xe điện 5 chỗ vận hành ổn định đường dài, cách âm tốt, giảm 15% EV.', 87, 1, '2026-12-06 23:05:56'),
(10, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 7 Plus', '65A-509.84', 4, 'Cần Thơ', 'Cái Răng', 5, 'Số tự động', 'ELECTRIC', 1090000, 4.9, 61, 'https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80', 'Xe điện 5 chỗ gầm cao linh hoạt, camera 360 hỗ trợ đỗ xe dễ dàng, giảm 15% EV.', 90, 1, '2026-12-06 23:05:56'),
(11, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Eco', '51K-777.01', 1, 'TP. Hồ Chí Minh', 'Quận 7', 7, 'Số tự động', 'ELECTRIC', 1750000, 5, 84, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'SUV điện 7 chỗ đầu bảng, 3 hàng ghế rộng rãi cho đại gia đình, giảm 15% EV.', 95, 1, '2026-12-06 23:05:56'),
(12, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Plus', '30K-666.02', 2, 'Hà Nội', 'Cầu Giấy', 7, 'Số tự động', 'ELECTRIC', 1950000, 5, 72, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Bản Plus 7 chỗ tiện nghi cao cấp, cửa sổ trời toàn cảnh, giảm 15% EV.', 92, 1, '2026-12-06 23:05:56'),
(13, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Eco', '43A-555.03', 3, 'Đà Nẵng', 'Hải Châu', 7, 'Số tự động', 'ELECTRIC', 1720000, 4.9, 59, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Xe điện 7 chỗ lý tưởng cho đoàn 5–7 người đi Bà Nà & Hội An, giảm 15% EV.', 90, 1, '2026-12-06 23:05:56'),
(14, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Plus', '65A-444.04', 4, 'Cần Thơ', 'Ninh Kiều', 7, 'Số tự động', 'ELECTRIC', 1880000, 4.9, 44, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Khoang hành khách 7 chỗ thoải mái cho chuyến đi gia đình miền Tây, giảm 15% EV.', 88, 1, '2026-12-06 23:05:56'),
(15, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Eco', '75A-333.05', 5, 'TP. Huế', 'Thuận Hóa', 7, 'Số tự động', 'ELECTRIC', 1700000, 4.9, 38, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Xe điện 7 chỗ gầm cao êm ái, phù hợp nhóm khách tham quan cố đô, giảm 15% EV.', 91, 1, '2026-12-06 23:05:56'),
(16, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Plus', '51K-222.06', 1, 'TP. Hồ Chí Minh', 'Bình Thạnh', 7, 'Số tự động', 'ELECTRIC', 1920000, 4.9, 67, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'SUV điện 7 chỗ trang bị đầy đủ an toàn chủ động, sạc đầy bàn giao, giảm 15% EV.', 94, 1, '2026-12-06 23:05:56'),
(17, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Eco', '30K-111.07', 2, 'Hà Nội', 'Đống Đa', 7, 'Số tự động', 'ELECTRIC', 1760000, 4.8, 55, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Xe điện 7 chỗ chạy êm không tiếng ồn, tiết kiệm chi phí đường dài, giảm 15% EV.', 86, 1, '2026-12-06 23:05:56'),
(18, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Plus', '43A-909.08', 3, 'Đà Nẵng', 'Thanh Khê', 7, 'Số tự động', 'ELECTRIC', 1900000, 5, 49, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'SUV điện 7 chỗ rộng rãi, cốp sau lớn chứa nhiều vali, giảm 15% EV.', 93, 1, '2026-12-06 23:05:56'),
(19, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Eco', '65A-808.09', 4, 'Cần Thơ', 'Bình Thủy', 7, 'Số tự động', 'ELECTRIC', 1740000, 4.8, 33, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Xe điện 7 chỗ vận hành mượt mà trên mọi cung đường đồng bằng, giảm 15% EV.', 89, 1, '2026-12-06 23:05:56'),
(20, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'VinFast VF 9 Plus', '75A-707.10', 5, 'TP. Huế', 'Phú Xuân', 7, 'Số tự động', 'ELECTRIC', 1860000, 4.9, 41, 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 'Xe điện 7 chỗ tiện nghi cao cấp, bàn giao pin >= 85%, giảm 15% EV.', 92, 1, '2026-12-06 23:05:56'),
(21, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Mazda CX-5 Luxury 5 chỗ', '51H-120.11', 1, 'TP. Hồ Chí Minh', 'Quận 1', 5, 'Số tự động', 'GASOLINE', 980000, 4.9, 145, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Crossover xăng 5 chỗ lái chuẩn xác, nội thất tinh tế, đầy đủ bảo hiểm.', 90, 1, '2026-12-06 23:05:56'),
(22, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Honda HR-V RS 5 chỗ', '30H-220.12', 2, 'Hà Nội', 'Ba Đình', 5, 'Số tự động', 'GASOLINE', 890000, 4.8, 118, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ nhỏ gọn linh hoạt, tiết kiệm nhiên liệu trong phố.', 85, 1, '2026-12-06 23:05:56'),
(23, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Hyundai Tucson 2.0 5 chỗ', '43H-320.13', 3, 'Đà Nẵng', 'Hải Châu', 5, 'Số tự động', 'GASOLINE', 1020000, 4.9, 92, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'SUV xăng 5 chỗ rộng rãi, phù hợp đi du lịch miền Trung.', 88, 1, '2026-12-06 23:05:56'),
(24, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Corolla Cross 5 chỗ', '65H-420.14', 4, 'Cần Thơ', 'Ninh Kiều', 5, 'Số tự động', 'GASOLINE', 950000, 4.9, 81, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ bền bỉ, vận hành êm ái, dễ lái cho mọi hành trình.', 92, 1, '2026-12-06 23:05:56'),
(25, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Kia Seltos 1.5 Turbo 5 chỗ', '75H-520.15', 5, 'TP. Huế', 'Thuận Hóa', 5, 'Số tự động', 'GASOLINE', 840000, 4.8, 74, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'SUV đô thị 5 chỗ trẻ trung, gầm cao thoáng tầm nhìn tại Huế.', 86, 1, '2026-12-06 23:05:56'),
(26, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Mazda CX-5 Signature 5 chỗ', '51H-620.16', 1, 'TP. Hồ Chí Minh', 'Quận 3', 5, 'Số tự động', 'GASOLINE', 1080000, 4.9, 110, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ bản cao cấp, cách âm tốt, sẵn sàng giao xe nhanh.', 94, 1, '2026-12-06 23:05:56'),
(27, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Camry 2.5Q 5 chỗ', '30H-720.17', 2, 'Hà Nội', 'Hoàn Kiếm', 5, 'Số tự động', 'GASOLINE', 1350000, 5, 97, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Sedan xăng 5 chỗ sang trọng, phù hợp tiếp khách & công tác.', 91, 1, '2026-12-06 23:05:56'),
(28, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Mitsubishi Xforce Ultimate 5 chỗ', '43H-820.18', 3, 'Đà Nẵng', 'Ngũ Hành Sơn', 5, 'Số tự động', 'GASOLINE', 860000, 4.8, 63, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ gầm cao 222mm, 4 chế độ lái linh hoạt.', 89, 1, '2026-12-06 23:05:56'),
(29, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Honda Civic RS 5 chỗ', '65H-920.19', 4, 'Cần Thơ', 'Ninh Kiều', 5, 'Số tự động', 'GASOLINE', 960000, 4.9, 58, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ thể thao, đầm chắc trên cao tốc miền Tây.', 87, 1, '2026-12-06 23:05:56'),
(30, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Hyundai Creta Cao cấp 5 chỗ', '75H-020.20', 5, 'TP. Huế', 'Phú Xuân', 5, 'Số tự động', 'GASOLINE', 820000, 4.8, 51, 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 'Xe xăng 5 chỗ tiện nghi hiện đại, bảo dưỡng định kỳ đầy đủ.', 90, 1, '2026-12-06 23:05:56'),
(31, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Innova Cross 7 chỗ', '43A-779.10', 3, 'Đà Nẵng', 'Hải Châu', 7, 'Số tự động', 'GASOLINE', 1100000, 4.9, 134, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'Xe 7 chỗ gia đình êm ái cho hành trình Đà Nẵng - Hội An - Huế.', 90, 1, '2026-12-06 23:05:56'),
(32, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Fortuner Legender 7 chỗ', '51H-130.21', 1, 'TP. Hồ Chí Minh', 'Quận 7', 7, 'Số tự động', 'GASOLINE', 1320000, 4.9, 116, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'SUV xăng 7 chỗ gầm cao khỏe khoắn, đi tỉnh & địa hình đa dạng.', 92, 1, '2026-12-06 23:05:56'),
(33, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Ford Everest Titanium 7 chỗ', '30H-230.22', 2, 'Hà Nội', 'Cầu Giấy', 7, 'Số tự động', 'GASOLINE', 1480000, 5, 104, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'SUV 7 chỗ cao cấp, không gian rộng và an toàn cho chuyến đi xa.', 89, 1, '2026-12-06 23:05:56'),
(34, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Mitsubishi Xpander Cross 7 chỗ', '65H-330.23', 4, 'Cần Thơ', 'Ninh Kiều', 7, 'Số tự động', 'GASOLINE', 850000, 4.8, 129, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'MPV 7 chỗ tiết kiệm nhiên liệu, ghế linh hoạt cho gia đình đông người.', 88, 1, '2026-12-06 23:05:56'),
(35, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Kia Sorento Signature 7 chỗ', '75H-430.24', 5, 'TP. Huế', 'Thuận Hóa', 7, 'Số tự động', 'GASOLINE', 1260000, 4.9, 79, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'Xe xăng 7 chỗ sang trọng, đủ tiện nghi cho chuyến đi gia đình.', 91, 1, '2026-12-06 23:05:56'),
(36, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Hyundai Custin 2.0 7 chỗ', '51H-530.25', 1, 'TP. Hồ Chí Minh', 'Quận 10', 7, 'Số tự động', 'GASOLINE', 1220000, 4.9, 86, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'MPV 7 chỗ cửa trượt tiện lợi, hàng ghế thương gia thoải mái.', 93, 1, '2026-12-06 23:05:56'),
(37, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Innova Cross G 7 chỗ', '30H-630.26', 2, 'Hà Nội', 'Thanh Xuân', 7, 'Số tự động', 'GASOLINE', 1050000, 4.8, 94, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'Xe 7 chỗ vận hành ổn định, dễ điều khiển cả phố và cao tốc.', 87, 1, '2026-12-06 23:05:56'),
(38, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Ford Everest Sport 7 chỗ', '43H-730.27', 3, 'Đà Nẵng', 'Cẩm Lệ', 7, 'Số tự động', 'GASOLINE', 1360000, 4.9, 71, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'SUV 7 chỗ ngoại hình thể thao, động cơ mạnh mẽ đường đèo dốc.', 90, 1, '2026-12-06 23:05:56'),
(39, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Toyota Veloz Cross Top 7 chỗ', '65H-830.28', 4, 'Cần Thơ', 'Cái Răng', 7, 'Số tự động', 'GASOLINE', 830000, 4.8, 108, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'Xe 7 chỗ gọn gàng, gập ghế phẳng linh hoạt chở nhiều đồ.', 85, 1, '2026-12-06 23:05:56'),
(40, 3, 'Lê Hoàng Chủ Xe', '0903333333', 'Mazda CX-8 Deluxe 7 chỗ', '75H-930.29', 5, 'TP. Huế', 'Phú Xuân', 7, 'Số tự động', 'GASOLINE', 1240000, 4.9, 66, 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 'SUV xăng 7 chỗ thiết kế lịch lãm, lái êm và bám đường tốt.', 92, 1, '2026-12-06 23:05:56');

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
(2, 'Trần Văn Tài', 'Tài xế Hùng', '0902222222', 'VinFast VF 8 Plus 5 chỗ', 'EV_4', 5, '51K-999.22', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 6, 100, 5, 48, 48, 'Xe điện 5 chỗ chuyên tuyến sân bay Tân Sơn Nhất & đi tỉnh, đón đúng giờ, lái êm.', 1),
(201, 'Tài xế XanhDi 201', 'Tài xế 201', '0912300001', 'VinFast VF 9 7 chỗ #201', 'EV_7', 7, '30K-201.07', 'Hà Nội', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 8, 98, 5, 41, 41, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(202, 'Tài xế XanhDi 202', 'Tài xế 202', '0912300002', 'Mazda CX-5 5 chỗ #202', 'GAS_7', 5, '43A-202.14', 'Đà Nẵng', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 9, 99, 5, 42, 42, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(203, 'Tài xế XanhDi 203', 'Tài xế 203', '0912300003', 'Toyota Innova 7 chỗ #203', 'GAS_7', 7, '75A-203.21', 'TP. Huế', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 3, 100, 5, 43, 43, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(204, 'Tài xế XanhDi 204', 'Tài xế 204', '0912300004', 'VinFast VF 6S 5 chỗ #204', 'EV_4', 5, '65A-204.28', 'Cần Thơ', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 4, 95, 5, 44, 44, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(205, 'Tài xế XanhDi 205', 'Tài xế 205', '0912300005', 'VinFast VF 9 7 chỗ #205', 'EV_7', 7, '51K-205.35', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 5, 96, 5, 45, 45, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(206, 'Tài xế XanhDi 206', 'Tài xế 206', '0912300006', 'Mazda CX-5 5 chỗ #206', 'GAS_7', 5, '30K-206.42', 'Hà Nội', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 6, 97, 5, 46, 46, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(207, 'Tài xế XanhDi 207', 'Tài xế 207', '0912300007', 'Toyota Innova 7 chỗ #207', 'GAS_7', 7, '43A-207.49', 'Đà Nẵng', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 7, 98, 5, 47, 47, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(208, 'Tài xế XanhDi 208', 'Tài xế 208', '0912300008', 'VinFast VF 6S 5 chỗ #208', 'EV_4', 5, '75A-208.56', 'TP. Huế', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 8, 99, 5, 48, 48, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(209, 'Tài xế XanhDi 209', 'Tài xế 209', '0912300009', 'VinFast VF 9 7 chỗ #209', 'EV_7', 7, '65A-209.63', 'Cần Thơ', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 9, 100, 5, 49, 49, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(210, 'Tài xế XanhDi 210', 'Tài xế 210', '0912300010', 'Mazda CX-5 5 chỗ #210', 'GAS_7', 5, '51K-210.70', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 3, 95, 5, 50, 50, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(211, 'Tài xế XanhDi 211', 'Tài xế 211', '0912300011', 'Toyota Innova 7 chỗ #211', 'GAS_7', 7, '30K-211.77', 'Hà Nội', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 4, 96, 5, 51, 51, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(212, 'Tài xế XanhDi 212', 'Tài xế 212', '0912300012', 'VinFast VF 6S 5 chỗ #212', 'EV_4', 5, '43A-212.84', 'Đà Nẵng', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 5, 97, 5, 52, 52, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(213, 'Tài xế XanhDi 213', 'Tài xế 213', '0912300013', 'VinFast VF 9 7 chỗ #213', 'EV_7', 7, '75A-213.91', 'TP. Huế', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 6, 98, 5, 53, 53, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(214, 'Tài xế XanhDi 214', 'Tài xế 214', '0912300014', 'Mazda CX-5 5 chỗ #214', 'GAS_7', 5, '65A-214.98', 'Cần Thơ', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 7, 99, 5, 54, 54, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(215, 'Tài xế XanhDi 215', 'Tài xế 215', '0912300015', 'Toyota Innova 7 chỗ #215', 'GAS_7', 7, '51K-215.05', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 8, 100, 5, 55, 55, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(216, 'Tài xế XanhDi 216', 'Tài xế 216', '0912300016', 'VinFast VF 6S 5 chỗ #216', 'EV_4', 5, '30K-216.12', 'Hà Nội', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 9, 95, 5, 56, 56, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(217, 'Tài xế XanhDi 217', 'Tài xế 217', '0912300017', 'VinFast VF 9 7 chỗ #217', 'EV_7', 7, '43A-217.19', 'Đà Nẵng', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 3, 96, 5, 57, 57, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(218, 'Tài xế XanhDi 218', 'Tài xế 218', '0912300018', 'Mazda CX-5 5 chỗ #218', 'GAS_7', 5, '75A-218.26', 'TP. Huế', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 4, 97, 5, 58, 58, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(219, 'Tài xế XanhDi 219', 'Tài xế 219', '0912300019', 'Toyota Innova 7 chỗ #219', 'GAS_7', 7, '65A-219.33', 'Cần Thơ', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 5, 98, 5, 59, 59, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(220, 'Tài xế XanhDi 220', 'Tài xế 220', '0912300020', 'VinFast VF 6S 5 chỗ #220', 'EV_4', 5, '51K-220.40', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 6, 99, 5, 60, 60, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(221, 'Tài xế XanhDi 221', 'Tài xế 221', '0912300021', 'VinFast VF 9 7 chỗ #221', 'EV_7', 7, '30K-221.47', 'Hà Nội', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 7, 100, 5, 61, 61, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(222, 'Tài xế XanhDi 222', 'Tài xế 222', '0912300022', 'Mazda CX-5 5 chỗ #222', 'GAS_7', 5, '43A-222.54', 'Đà Nẵng', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 8, 95, 5, 62, 62, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(223, 'Tài xế XanhDi 223', 'Tài xế 223', '0912300023', 'Toyota Innova 7 chỗ #223', 'GAS_7', 7, '75A-223.61', 'TP. Huế', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 9, 96, 5, 63, 63, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(224, 'Tài xế XanhDi 224', 'Tài xế 224', '0912300024', 'VinFast VF 6S 5 chỗ #224', 'EV_4', 5, '65A-224.68', 'Cần Thơ', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 3, 97, 5, 64, 64, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(225, 'Tài xế XanhDi 225', 'Tài xế 225', '0912300025', 'VinFast VF 9 7 chỗ #225', 'EV_7', 7, '51K-225.75', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 4, 98, 5, 20, 20, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(226, 'Tài xế XanhDi 226', 'Tài xế 226', '0912300026', 'Mazda CX-5 5 chỗ #226', 'GAS_7', 5, '30K-226.82', 'Hà Nội', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 5, 99, 5, 21, 21, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(227, 'Tài xế XanhDi 227', 'Tài xế 227', '0912300027', 'Toyota Innova 7 chỗ #227', 'GAS_7', 7, '43A-227.89', 'Đà Nẵng', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 6, 100, 5, 22, 22, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(228, 'Tài xế XanhDi 228', 'Tài xế 228', '0912300028', 'VinFast VF 6S 5 chỗ #228', 'EV_4', 5, '75A-228.96', 'TP. Huế', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 7, 95, 5, 23, 23, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(229, 'Tài xế XanhDi 229', 'Tài xế 229', '0912300029', 'VinFast VF 9 7 chỗ #229', 'EV_7', 7, '65A-229.03', 'Cần Thơ', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 8, 96, 5, 24, 24, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(230, 'Tài xế XanhDi 230', 'Tài xế 230', '0912300030', 'Mazda CX-5 5 chỗ #230', 'GAS_7', 5, '51K-230.10', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 9, 97, 5, 25, 25, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(231, 'Tài xế XanhDi 231', 'Tài xế 231', '0912300031', 'Toyota Innova 7 chỗ #231', 'GAS_7', 7, '30K-231.17', 'Hà Nội', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 3, 98, 5, 26, 26, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(232, 'Tài xế XanhDi 232', 'Tài xế 232', '0912300032', 'VinFast VF 6S 5 chỗ #232', 'EV_4', 5, '43A-232.24', 'Đà Nẵng', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 4, 99, 5, 27, 27, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(233, 'Tài xế XanhDi 233', 'Tài xế 233', '0912300033', 'VinFast VF 9 7 chỗ #233', 'EV_7', 7, '75A-233.31', 'TP. Huế', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 5, 100, 5, 28, 28, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(234, 'Tài xế XanhDi 234', 'Tài xế 234', '0912300034', 'Mazda CX-5 5 chỗ #234', 'GAS_7', 5, '65A-234.38', 'Cần Thơ', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 6, 95, 5, 29, 29, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(235, 'Tài xế XanhDi 235', 'Tài xế 235', '0912300035', 'Toyota Innova 7 chỗ #235', 'GAS_7', 7, '51K-235.45', 'TP. Hồ Chí Minh', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 7, 96, 5, 30, 30, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(236, 'Tài xế XanhDi 236', 'Tài xế 236', '0912300036', 'VinFast VF 6S 5 chỗ #236', 'EV_4', 5, '30K-236.52', 'Hà Nội', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80', 8, 97, 5, 31, 31, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(237, 'Tài xế XanhDi 237', 'Tài xế 237', '0912300037', 'VinFast VF 9 7 chỗ #237', 'EV_7', 7, '43A-237.59', 'Đà Nẵng', 'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80', 9, 98, 5, 32, 32, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(238, 'Tài xế XanhDi 238', 'Tài xế 238', '0912300038', 'Mazda CX-5 5 chỗ #238', 'GAS_7', 5, '75A-238.66', 'TP. Huế', 'https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80', 3, 99, 5, 33, 33, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1),
(239, 'Tài xế XanhDi 239', 'Tài xế 239', '0912300039', 'Toyota Innova 7 chỗ #239', 'GAS_7', 7, '65A-239.73', 'Cần Thơ', 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80', 4, 100, 5, 34, 34, 'Tài xế đối tác XanhDi phục vụ đúng giờ, sạch sẽ, an toàn.', 1);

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
(1, 1, 'Chào mừng bạn đến với XanhDi', 'Ví XanhDi của bạn đã sẵn sàng với số dư demo 5.000.000đ. Kiểm tra GPLX tại mục Hồ sơ & GPLX.', '/customer/profile', 0, '2026-12-06 23:05:56'),
(2, 2, 'Kênh Tài xế XanhDi đã kích hoạt', 'Hồ sơ và GPLX của bạn đã được xác minh. Sẵn sàng nhận các chuyến đặt đích danh.', '/driver/waiting-rides', 0, '2026-12-06 23:05:56'),
(3, 3, 'Kênh Chủ xe XanhDi đã kích hoạt', 'Bạn có thể quản lý đơn thuê, bàn giao xe và đối soát ví/tạm giữ 24h.', '/owner/dashboard', 0, '2026-12-06 23:05:56'),
(4, 8, 'Phiên chat mới #XD-SUP-83851100', 'Hệ thống vừa phân bổ ngẫu nhiên khách Nguyễn Minh Quân cho bạn. Bấm vào Bàn Hỗ trợ để trả lời ngay.', '/support/desk?ticket=XD-SUP-83851100', 0, '2026-12-06 23:58:03'),
(5, 1, 'CSKH Lê Ngọc Bảo Trâm đã phản hồi #XD-SUP-83851100', 'tôi có thể giúp gì dc cho bạn', '/home', 0, '2026-12-07 00:00:28'),
(6, 10, 'Phiên chat mới #XD-SUP-40717101', 'Hệ thống vừa phân bổ ngẫu nhiên khách Lê Ngọc Bảo Trâm cho bạn. Bấm vào Bàn Hỗ trợ để trả lời ngay.', '/support/desk?ticket=XD-SUP-40717101', 0, '2026-12-07 00:00:40'),
(7, 9, 'Phiên chat mới #XD-SUP-7920100', 'Hệ thống vừa phân bổ ngẫu nhiên khách Nguyễn Minh Quân cho bạn. Bấm vào Bàn Hỗ trợ để trả lời ngay.', '/support/desk?ticket=XD-SUP-7920100', 0, '2026-12-07 00:06:47'),
(8, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-7920100', 'xin chào bạn', '/home', 0, '2026-12-07 00:07:41'),
(9, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-7920100', 'khỏe', '/home', 0, '2026-12-07 00:07:51'),
(10, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-7920100', 'oke eiu', '/home', 0, '2026-12-07 00:08:17'),
(11, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-83851100', 'hi', '/home', 0, '2026-12-07 00:23:18'),
(12, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-83851100', 'hi', '/home', 0, '2026-12-07 00:23:46'),
(13, 7, 'Phiên chat mới #XD-SUP-28602100', 'Hệ thống vừa chia ngẫu nhiên khách Nguyễn Minh Quân cho bạn.', '/support/desk?ticket=XD-SUP-28602100', 0, '2026-12-07 00:23:48'),
(14, 6, 'Phiên chat mới #XD-SUP-34187101', 'Hệ thống vừa chia ngẫu nhiên khách Nguyễn Minh Quân cho bạn.', '/support/desk?ticket=XD-SUP-34187101', 0, '2026-12-07 00:23:54'),
(15, 9, 'Phiên chat mới #XD-SUP-36543102', 'Hệ thống vừa chia ngẫu nhiên khách Nguyễn Minh Quân cho bạn.', '/support/desk?ticket=XD-SUP-36543102', 0, '2026-12-07 00:23:56'),
(16, 1, 'CSKH Phạm Tuấn Kiệt đã phản hồi #XD-SUP-36543102', 'chào', '/home', 0, '2026-12-07 00:24:20');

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

--
-- Dumping data for table `support_messages`
--

INSERT INTO `support_messages` (`id`, `ticket_code`, `sender_role`, `sender_name`, `message`, `created_at`) VALUES
(1, 'XD-SUP-83851100', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Lê Ngọc Bảo Trâm (CS-003).', '2026-12-06 23:58:03'),
(2, 'XD-SUP-83851100', 'SUPPORT', 'Lê Ngọc Bảo Trâm', 'Chào Nguyễn Minh Quân, mình là Lê Ngọc Bảo Trâm (Mã NV: CS-003) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề đang gặp phải để mình hỗ trợ ngay nhé!', '2026-12-06 23:58:03'),
(3, 'XD-SUP-83851100', 'CUSTOMER', 'Nguyễn Minh Quân', 'xin chào bạn', '2026-12-06 23:58:32'),
(4, 'XD-SUP-83851100', 'SUPPORT', 'Lê Ngọc Bảo Trâm', 'tôi có thể giúp gì dc cho bạn', '2026-12-07 00:00:28'),
(5, 'XD-SUP-40717101', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Võ Thảo Vy (CS-005).', '2026-12-07 00:00:40'),
(6, 'XD-SUP-40717101', 'SUPPORT', 'Võ Thảo Vy', 'Chào Lê Ngọc Bảo Trâm, mình là Võ Thảo Vy (Mã NV: CS-005) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề đang gặp phải để mình hỗ trợ ngay nhé!', '2026-12-07 00:00:40'),
(7, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Phạm Tuấn Kiệt (CS-004).', '2026-12-07 00:06:47'),
(8, 'XD-SUP-7920100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'Chào Nguyễn Minh Quân, mình là Phạm Tuấn Kiệt (Mã NV: CS-004) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề đang gặp phải để mình hỗ trợ ngay nhé!', '2026-12-07 00:06:47'),
(9, 'XD-SUP-7920100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'xin chào bạn', '2026-12-07 00:07:41'),
(10, 'XD-SUP-7920100', 'CUSTOMER', 'Nguyễn Minh Quân', 'bạn khỏe ko', '2026-12-07 00:07:47'),
(11, 'XD-SUP-7920100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'khỏe', '2026-12-07 00:07:51'),
(12, 'XD-SUP-7920100', 'CUSTOMER', 'Nguyễn Minh Quân', 'cảm ơn b nhé', '2026-12-07 00:08:06'),
(13, 'XD-SUP-7920100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'oke eiu', '2026-12-07 00:08:17'),
(14, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt đã chuyển trạng thái phiên hỗ trợ sang: CLOSED', '2026-12-07 00:08:23'),
(15, 'XD-SUP-7920100', 'CUSTOMER', 'Nguyễn Minh Quân', 'helllo', '2026-12-07 00:08:30'),
(16, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt đã chuyển trạng thái phiên hỗ trợ sang: OPEN', '2026-12-07 00:10:50'),
(17, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt đã chuyển trạng thái phiên hỗ trợ sang: IN_PROGRESS', '2026-12-07 00:10:53'),
(18, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt đã chuyển trạng thái phiên hỗ trợ sang: RESOLVED', '2026-12-07 00:10:55'),
(19, 'XD-SUP-7920100', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt đã chuyển trạng thái phiên hỗ trợ sang: CLOSED', '2026-12-07 00:10:56'),
(20, 'XD-SUP-83851100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'hi', '2026-12-07 00:23:18'),
(21, 'XD-SUP-83851100', 'SUPPORT', 'Phạm Tuấn Kiệt', 'hi', '2026-12-07 00:23:46'),
(22, 'XD-SUP-28602100', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Nguyễn Hải Đăng (CS-002).', '2026-12-07 00:23:48'),
(23, 'XD-SUP-28602100', 'SUPPORT', 'Nguyễn Hải Đăng', 'Chào Nguyễn Minh Quân, mình là Nguyễn Hải Đăng (Mã NV: CS-002) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!', '2026-12-07 00:23:48'),
(24, 'XD-SUP-34187101', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Trần Thị Minh Anh (CS-001).', '2026-12-07 00:23:54'),
(25, 'XD-SUP-34187101', 'SUPPORT', 'Trần Thị Minh Anh', 'Chào Nguyễn Minh Quân, mình là Trần Thị Minh Anh (Mã NV: CS-001) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!', '2026-12-07 00:23:54'),
(26, 'XD-SUP-36543102', 'SYSTEM', 'Hệ thống', 'Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên Phạm Tuấn Kiệt (CS-004).', '2026-12-07 00:23:56'),
(27, 'XD-SUP-36543102', 'SUPPORT', 'Phạm Tuấn Kiệt', 'Chào Nguyễn Minh Quân, mình là Phạm Tuấn Kiệt (Mã NV: CS-004) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!', '2026-12-07 00:23:56'),
(28, 'XD-SUP-36543102', 'CUSTOMER', 'Nguyễn Minh Quân', 'hi', '2026-12-07 00:24:17'),
(29, 'XD-SUP-36543102', 'SUPPORT', 'Phạm Tuấn Kiệt', 'chào', '2026-12-07 00:24:20'),
(30, 'XD-SUP-36543102', 'SYSTEM', 'Hệ thống', 'Nhân viên Phạm Tuấn Kiệt (CS-004) đã kết thúc phiên hỗ trợ. Cảm ơn bạn đã đồng hành cùng XanhDi!', '2026-12-07 00:24:23');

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

--
-- Dumping data for table `support_tickets`
--

INSERT INTO `support_tickets` (`ticket_code`, `user_id`, `customer_name`, `customer_phone`, `assigned_staff_id`, `assigned_staff_code`, `assigned_staff_name`, `reference_code`, `category`, `subject`, `content`, `status`, `staff_reply`, `created_at`, `updated_at`) VALUES
('XD-SUP-28602100', 1, 'Nguyễn Minh Quân', '0901111111', 7, 'CS-002', 'Nguyễn Hải Đăng', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Nguyễn Minh Quân', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'IN_PROGRESS', 'Chào Nguyễn Minh Quân, mình là Nguyễn Hải Đăng (Mã NV: CS-002) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!', '2026-12-07 00:23:48', '2026-12-07 00:23:48'),
('XD-SUP-34187101', 1, 'Nguyễn Minh Quân', '0901111111', 6, 'CS-001', 'Trần Thị Minh Anh', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Nguyễn Minh Quân', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'IN_PROGRESS', 'Chào Nguyễn Minh Quân, mình là Trần Thị Minh Anh (Mã NV: CS-001) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!', '2026-12-07 00:23:54', '2026-12-07 00:23:54'),
('XD-SUP-36543102', 1, 'Nguyễn Minh Quân', '0901111111', 9, 'CS-004', 'Phạm Tuấn Kiệt', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Nguyễn Minh Quân', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'CLOSED', 'chào', '2026-12-07 00:23:56', '2026-12-07 00:24:23'),
('XD-SUP-40717101', 8, 'Lê Ngọc Bảo Trâm', '0906666668', 10, 'CS-005', 'Võ Thảo Vy', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Lê Ngọc Bảo Trâm', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'IN_PROGRESS', 'Chào Lê Ngọc Bảo Trâm, mình là Võ Thảo Vy (Mã NV: CS-005) từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề đang gặp phải để mình hỗ trợ ngay nhé!', '2026-12-07 00:00:40', '2026-12-07 00:00:40'),
('XD-SUP-7920100', 1, 'Nguyễn Minh Quân', '0901111111', 9, 'CS-004', 'Phạm Tuấn Kiệt', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Nguyễn Minh Quân', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'CLOSED', 'oke eiu', '2026-12-07 00:06:47', '2026-12-07 00:10:56'),
('XD-SUP-83851100', 1, 'Nguyễn Minh Quân', '0901111111', 8, 'CS-003', 'Lê Ngọc Bảo Trâm', NULL, 'LIVE_CHAT', 'Hỗ trợ trực tuyến - Nguyễn Minh Quân', 'Khách bấm chọn Gặp nhân viên hỗ trợ', 'IN_PROGRESS', 'hi', '2026-12-06 23:58:03', '2026-12-07 00:23:46');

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
(1, NULL, 'Nguyễn Minh Quân', '0901111111', 'khach@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'CUSTOMER', 'APPROVED', 1, 1, '079096009988', '790888666555', 'B2', '10/2031', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(2, NULL, 'Trần Văn Tài', '0902222222', 'taixe@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095001122', '790123456789', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(3, NULL, 'Lê Hoàng Chủ Xe', '0903333333', 'chuxe@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'OWNER', 'APPROVED', 1, 1, '079092003344', '790444555666', 'B2', '08/2030', 'VERIFIED', 'TP. Hồ Chí Minh', 'VinFast VF 8 Plus 2024 - 51K-868.68', '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(4, 'OP-001', 'Phạm Minh Vận Hành', '0904444444', 'vanhanh@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'OPERATOR', 'APPROVED', 1, 1, '079091005566', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:05:56', '2026-12-06 23:36:38'),
(5, 'SA-001', 'Nguyễn Quốc SuperAdmin', '0905555555', 'superadmin@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'ADMIN', 'APPROVED', 1, 1, '079090007788', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:05:56', '2026-12-06 23:36:38'),
(6, 'CS-001', 'Trần Thị Minh Anh', '0906666666', 'cskh1@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'SUPPORT', 'APPROVED', 1, 1, '079093009900', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:05:56', '2026-12-06 23:45:21'),
(7, 'CS-002', 'Nguyễn Hải Đăng', '0906666667', 'cskh2@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'SUPPORT', 'APPROVED', 1, 1, '079093009902', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:45:21', '2026-12-06 23:45:21'),
(8, 'CS-003', 'Lê Ngọc Bảo Trâm', '0906666668', 'cskh3@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'SUPPORT', 'APPROVED', 1, 1, '079093009903', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:45:21', '2026-12-06 23:45:21'),
(9, 'CS-004', 'Phạm Tuấn Kiệt', '0906666669', 'cskh4@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'SUPPORT', 'APPROVED', 1, 1, '079093009904', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:45:21', '2026-12-07 00:22:24'),
(10, 'CS-005', 'Võ Thảo Vy', '0906666670', 'cskh5@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'SUPPORT', 'APPROVED', 1, 1, '079093009905', NULL, NULL, NULL, 'UNVERIFIED', 'Toàn quốc', NULL, '2026-12-06 23:45:21', '2026-12-06 23:45:21'),
(201, NULL, 'Tài xế XanhDi 201', '0912300001', 'driver201@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000201', '790000000201', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(202, NULL, 'Tài xế XanhDi 202', '0912300002', 'driver202@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000202', '790000000202', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(203, NULL, 'Tài xế XanhDi 203', '0912300003', 'driver203@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000203', '790000000203', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(204, NULL, 'Tài xế XanhDi 204', '0912300004', 'driver204@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000204', '790000000204', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(205, NULL, 'Tài xế XanhDi 205', '0912300005', 'driver205@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000205', '790000000205', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(206, NULL, 'Tài xế XanhDi 206', '0912300006', 'driver206@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000206', '790000000206', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(207, NULL, 'Tài xế XanhDi 207', '0912300007', 'driver207@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000207', '790000000207', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(208, NULL, 'Tài xế XanhDi 208', '0912300008', 'driver208@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000208', '790000000208', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(209, NULL, 'Tài xế XanhDi 209', '0912300009', 'driver209@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000209', '790000000209', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(210, NULL, 'Tài xế XanhDi 210', '0912300010', 'driver210@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000210', '790000000210', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(211, NULL, 'Tài xế XanhDi 211', '0912300011', 'driver211@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000211', '790000000211', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(212, NULL, 'Tài xế XanhDi 212', '0912300012', 'driver212@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000212', '790000000212', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(213, NULL, 'Tài xế XanhDi 213', '0912300013', 'driver213@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000213', '790000000213', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(214, NULL, 'Tài xế XanhDi 214', '0912300014', 'driver214@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000214', '790000000214', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(215, NULL, 'Tài xế XanhDi 215', '0912300015', 'driver215@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000215', '790000000215', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(216, NULL, 'Tài xế XanhDi 216', '0912300016', 'driver216@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000216', '790000000216', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(217, NULL, 'Tài xế XanhDi 217', '0912300017', 'driver217@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000217', '790000000217', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(218, NULL, 'Tài xế XanhDi 218', '0912300018', 'driver218@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000218', '790000000218', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(219, NULL, 'Tài xế XanhDi 219', '0912300019', 'driver219@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000219', '790000000219', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(220, NULL, 'Tài xế XanhDi 220', '0912300020', 'driver220@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000220', '790000000220', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(221, NULL, 'Tài xế XanhDi 221', '0912300021', 'driver221@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000221', '790000000221', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(222, NULL, 'Tài xế XanhDi 222', '0912300022', 'driver222@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000222', '790000000222', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(223, NULL, 'Tài xế XanhDi 223', '0912300023', 'driver223@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000223', '790000000223', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(224, NULL, 'Tài xế XanhDi 224', '0912300024', 'driver224@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000224', '790000000224', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(225, NULL, 'Tài xế XanhDi 225', '0912300025', 'driver225@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000225', '790000000225', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(226, NULL, 'Tài xế XanhDi 226', '0912300026', 'driver226@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000226', '790000000226', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(227, NULL, 'Tài xế XanhDi 227', '0912300027', 'driver227@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000227', '790000000227', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(228, NULL, 'Tài xế XanhDi 228', '0912300028', 'driver228@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000228', '790000000228', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(229, NULL, 'Tài xế XanhDi 229', '0912300029', 'driver229@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000229', '790000000229', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(230, NULL, 'Tài xế XanhDi 230', '0912300030', 'driver230@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000230', '790000000230', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(231, NULL, 'Tài xế XanhDi 231', '0912300031', 'driver231@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000231', '790000000231', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(232, NULL, 'Tài xế XanhDi 232', '0912300032', 'driver232@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000232', '790000000232', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(233, NULL, 'Tài xế XanhDi 233', '0912300033', 'driver233@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000233', '790000000233', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(234, NULL, 'Tài xế XanhDi 234', '0912300034', 'driver234@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000234', '790000000234', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(235, NULL, 'Tài xế XanhDi 235', '0912300035', 'driver235@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000235', '790000000235', 'B2', '12/2030', 'VERIFIED', 'TP. Hồ Chí Minh', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(236, NULL, 'Tài xế XanhDi 236', '0912300036', 'driver236@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000236', '790000000236', 'B2', '12/2030', 'VERIFIED', 'Hà Nội', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(237, NULL, 'Tài xế XanhDi 237', '0912300037', 'driver237@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000237', '790000000237', 'B2', '12/2030', 'VERIFIED', 'Đà Nẵng', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(238, NULL, 'Tài xế XanhDi 238', '0912300038', 'driver238@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000238', '790000000238', 'B2', '12/2030', 'VERIFIED', 'TP. Huế', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56'),
(239, NULL, 'Tài xế XanhDi 239', '0912300039', 'driver239@xanhdi.vn', '4b9a5405323a44a6ccf2568f65aa95da18da5fcd1b49ebd3be966e43b30efeda', 'DRIVER', 'APPROVED', 1, 1, '079095000239', '790000000239', 'B2', '12/2030', 'VERIFIED', 'Cần Thơ', NULL, '2026-12-06 23:05:56', '2026-12-06 23:05:56');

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
(1, 4800000, '2026-12-06 23:28:05'),
(2, 500000, '2026-12-06 23:05:56'),
(3, 500000, '2026-12-06 23:05:56'),
(4, 0, '2026-12-06 23:05:56'),
(5, 0, '2026-12-06 23:05:56'),
(6, 0, '2026-12-06 23:05:56'),
(7, 0, '2026-12-06 23:45:21'),
(8, 0, '2026-12-06 23:45:21'),
(9, 0, '2026-12-06 23:45:21'),
(10, 0, '2026-12-06 23:45:21');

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
('TX-1796574485481-1000', 1, 'WITHDRAW', -200000, 4800000, NULL, 'Rút về sadsa-100000', '2026-12-06 23:28:05');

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
-- Indexes for table `driver_profiles`
--
ALTER TABLE `driver_profiles`
  ADD PRIMARY KEY (`id`);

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
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `cars`
--
ALTER TABLE `cars`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `provinces`
--
ALTER TABLE `provinces`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `support_messages`
--
ALTER TABLE `support_messages`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=240;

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
