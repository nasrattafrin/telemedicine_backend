-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 27, 2026 at 08:15 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `telemedicine`
--

-- --------------------------------------------------------

--
-- Table structure for table `access_logs`
--

CREATE TABLE `access_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `action` varchar(50) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--

CREATE TABLE `appointments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `slot_id` bigint(20) UNSIGNED NOT NULL,
  `booked_by_user_id` bigint(20) UNSIGNED NOT NULL,
  `parent_appointment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `type` enum('new','followup') NOT NULL DEFAULT 'new',
  `status` enum('pending_payment','confirmed','in_progress','completed','cancelled','expired','patient_no_show','doctor_no_show') NOT NULL DEFAULT 'pending_payment',
  `fee_snapshot` int(10) UNSIGNED NOT NULL,
  `commission_percent` tinyint(3) UNSIGNED NOT NULL DEFAULT 15,
  `reschedule_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `appointments`
--

INSERT INTO `appointments` (`id`, `patient_profile_id`, `doctor_id`, `slot_id`, `booked_by_user_id`, `parent_appointment_id`, `type`, `status`, `fee_snapshot`, `commission_percent`, `reschedule_count`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 4, 3, NULL, 'new', 'expired', 150000, 15, 0, '2026-12-27 00:40:27', '2026-12-27 00:50:29');

-- --------------------------------------------------------

--
-- Table structure for table `appointment_intakes`
--

CREATE TABLE `appointment_intakes` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `symptoms` text NOT NULL,
  `duration` varchar(100) NOT NULL,
  `current_medicines` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `appointment_intakes`
--

INSERT INTO `appointment_intakes` (`id`, `appointment_id`, `symptoms`, `duration`, `current_medicines`, `created_at`, `updated_at`) VALUES
(1, 1, 'Fever. 104 degree fever', '3', 'napa', '2026-12-27 00:40:27', '2026-12-27 00:40:27');

-- --------------------------------------------------------

--
-- Table structure for table `appointment_status_logs`
--

CREATE TABLE `appointment_status_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `from_status` varchar(30) DEFAULT NULL,
  `to_status` varchar(30) NOT NULL,
  `changed_by` bigint(20) UNSIGNED DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `appointment_status_logs`
--

INSERT INTO `appointment_status_logs` (`id`, `appointment_id`, `from_status`, `to_status`, `changed_by`, `reason`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-27 00:40:27', '2026-12-27 00:40:27'),
(2, 1, 'pending_payment', 'expired', NULL, 'Payment time is over', '2026-12-27 00:50:29', '2026-12-27 00:50:29');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1798351168),
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1798351168;', 1798351168);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `consultations`
--

CREATE TABLE `consultations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `room_id` varchar(100) NOT NULL,
  `started_at` datetime DEFAULT NULL,
  `ended_at` datetime DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `diagnosis` text DEFAULT NULL,
  `advice` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `doctor_documents`
--

CREATE TABLE `doctor_documents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `type` enum('bmdc_certificate','degree','identity') NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `reviewed_by` bigint(20) UNSIGNED DEFAULT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `doctor_documents`
--

INSERT INTO `doctor_documents` (`id`, `doctor_id`, `type`, `file_path`, `reviewed_by`, `status`, `created_at`, `updated_at`) VALUES
(1, 1, 'identity', 'doctor-documents/1/51IO2GLvh0BFiPvxVCp7Tofp6EQ1cPo2PnsTP81l.jpg', 1, 'approved', '2026-12-26 23:52:53', '2026-12-26 23:53:15'),
(2, 1, 'degree', 'doctor-documents/1/uZKDXlK2aqadq8Tf0f3hbLDiJ1tN6kHqb576fK2x.jpg', 1, 'approved', '2026-12-26 23:52:56', '2026-12-26 23:53:17'),
(3, 1, 'bmdc_certificate', 'doctor-documents/1/lxPVXHftFQJe7poOLLeshzABQSwaFex7ZUIoC4m4.jpg', 1, 'approved', '2026-12-26 23:53:01', '2026-12-26 23:53:18');

-- --------------------------------------------------------

--
-- Table structure for table `doctor_profiles`
--

CREATE TABLE `doctor_profiles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `bmdc_no` varchar(50) NOT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `qualifications` text DEFAULT NULL,
  `languages` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`languages`)),
  `experience_years` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `fee` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `followup_days` tinyint(3) UNSIGNED NOT NULL DEFAULT 7,
  `verification_status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `rejection_reason` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `doctor_profiles`
--

INSERT INTO `doctor_profiles` (`id`, `user_id`, `bmdc_no`, `gender`, `qualifications`, `languages`, `experience_years`, `fee`, `followup_days`, `verification_status`, `rejection_reason`, `created_at`, `updated_at`) VALUES
(1, 4, 'A-00000', 'male', 'MBBs', '[\"English\",\"Bangla\"]', 15, 150000, 7, 'approved', NULL, '2026-12-26 22:23:02', '2026-12-26 23:53:23');

-- --------------------------------------------------------

--
-- Table structure for table `doctor_schedules`
--

CREATE TABLE `doctor_schedules` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `slot_minutes` smallint(5) UNSIGNED NOT NULL DEFAULT 15,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `doctor_schedules`
--

INSERT INTO `doctor_schedules` (`id`, `doctor_id`, `weekday`, `start_time`, `end_time`, `slot_minutes`, `created_at`, `updated_at`) VALUES
(1, 1, 2, '10:00:00', '23:57:00', 20, '2026-12-26 23:57:32', '2026-12-26 23:57:32');

-- --------------------------------------------------------

--
-- Table structure for table `doctor_specialty`
--

CREATE TABLE `doctor_specialty` (
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `specialty_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `doctor_specialty`
--

INSERT INTO `doctor_specialty` (`doctor_id`, `specialty_id`) VALUES
(1, 3);

-- --------------------------------------------------------

--
-- Table structure for table `emergency_cards`
--

CREATE TABLE `emergency_cards` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `public_code` varchar(64) NOT NULL,
  `visible_fields` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`visible_fields`)),
  `contact_name` varchar(255) NOT NULL,
  `contact_phone` varchar(20) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `medical_files`
--

CREATE TABLE `medical_files` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `uploaded_by` bigint(20) UNSIGNED NOT NULL,
  `type` enum('lab_report','imaging','prescription','other') NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `medicines`
--

CREATE TABLE `medicines` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `brand_name` varchar(255) NOT NULL,
  `generic_name` varchar(255) NOT NULL,
  `strength` varchar(50) NOT NULL,
  `form` varchar(50) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `sender_id` bigint(20) UNSIGNED NOT NULL,
  `body` text DEFAULT NULL,
  `attachment_path` varchar(255) DEFAULT NULL,
  `read_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_12_24_061929_create_personal_access_tokens_table', 1),
(5, '2026_12_24_063153_create_profile_tables', 1),
(6, '2026_12_24_063251_create_booking_tables', 1),
(7, '2026_12_24_063313_create_medical_tables', 1);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `patient_allergies`
--

CREATE TABLE `patient_allergies` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `substance` varchar(255) NOT NULL,
  `reaction` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `patient_profiles`
--

CREATE TABLE `patient_profiles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `account_user_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `relation` enum('self','parent','child','spouse','other') NOT NULL DEFAULT 'self',
  `date_of_birth` date NOT NULL,
  `gender` varchar(20) NOT NULL,
  `blood_group` varchar(5) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `patient_profiles`
--

INSERT INTO `patient_profiles` (`id`, `account_user_id`, `name`, `relation`, `date_of_birth`, `gender`, `blood_group`, `created_at`, `updated_at`) VALUES
(1, 2, 'Test Patient', 'self', '1994-05-01', 'male', NULL, '2026-12-24 00:48:56', '2026-12-24 00:48:56'),
(2, 3, 'anika', 'self', '2010-06-29', 'female', NULL, '2026-12-26 21:49:23', '2026-12-26 21:49:23'),
(3, 3, 'safat', 'child', '2019-06-20', 'male', 'O+', '2026-12-27 00:00:41', '2026-12-27 00:00:41');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `gateway` varchar(50) NOT NULL,
  `transaction_id` varchar(255) NOT NULL,
  `amount` int(10) UNSIGNED NOT NULL,
  `status` enum('initiated','paid','failed') NOT NULL DEFAULT 'initiated',
  `verified_at` datetime DEFAULT NULL,
  `gateway_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`gateway_response`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 2, 'web', '876493e5c7d910f4447bdafca6ccb681cecc139362329c9297084ebd9fed5037', '[\"*\"]', NULL, NULL, '2026-12-24 00:48:56', '2026-12-24 00:48:56'),
(5, 'App\\Models\\User', 1, 'web', '714cafe9d21da477458c4ed46da4992304fad02c1c368dd5d99e7cbbf455d7a5', '[\"*\"]', '2026-12-27 00:26:08', NULL, '2026-12-26 22:27:09', '2026-12-27 00:26:08'),
(8, 'App\\Models\\User', 3, 'web', '557990b51febb75ab5fa08bb7232892419555cb15fca8ed19aba4e87b1cd7046', '[\"*\"]', '2026-12-27 00:50:29', NULL, '2026-12-26 23:58:29', '2026-12-27 00:50:29');

-- --------------------------------------------------------

--
-- Table structure for table `prescriptions`
--

CREATE TABLE `prescriptions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `consultation_id` bigint(20) UNSIGNED NOT NULL,
  `version` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `verify_code` varchar(64) NOT NULL,
  `status` enum('active','replaced') NOT NULL DEFAULT 'active',
  `issued_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `prescription_items`
--

CREATE TABLE `prescription_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `prescription_id` bigint(20) UNSIGNED NOT NULL,
  `medicine_id` bigint(20) UNSIGNED NOT NULL,
  `dose` varchar(100) NOT NULL,
  `frequency` varchar(50) NOT NULL,
  `duration_days` smallint(5) UNSIGNED NOT NULL,
  `instructions` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `record_consents`
--

CREATE TABLE `record_consents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `refunds`
--

CREATE TABLE `refunds` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `payment_id` bigint(20) UNSIGNED NOT NULL,
  `amount` int(10) UNSIGNED NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('requested','processed','failed') NOT NULL DEFAULT 'requested',
  `processed_by` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `appointment_id` bigint(20) UNSIGNED NOT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL,
  `comment` text DEFAULT NULL,
  `is_visible` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `schedule_exceptions`
--

CREATE TABLE `schedule_exceptions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `date` date NOT NULL,
  `type` enum('leave','extra') NOT NULL,
  `start_time` time DEFAULT NULL,
  `end_time` time DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('W21liHe212DG2wPryAj39GKyVg9nNEJk0g6UmlLM', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Code/1.151.1 Chrome/150.0.7871.250 Electron/43.8.13 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoibllMVGQzeFMwb25selVqZDZ0WTdLYlVYOHlNZFF6OWJvRzFqUTQzUyI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1798094748);

-- --------------------------------------------------------

--
-- Table structure for table `slots`
--

CREATE TABLE `slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `doctor_id` bigint(20) UNSIGNED NOT NULL,
  `starts_at` datetime NOT NULL,
  `ends_at` datetime NOT NULL,
  `status` enum('open','held','booked','blocked') NOT NULL DEFAULT 'open',
  `held_until` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `slots`
--

INSERT INTO `slots` (`id`, `doctor_id`, `starts_at`, `ends_at`, `status`, `held_until`, `created_at`, `updated_at`) VALUES
(1, 1, '2026-12-29 04:00:00', '2026-12-29 04:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(2, 1, '2026-12-29 04:20:00', '2026-12-29 04:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(3, 1, '2026-12-29 04:40:00', '2026-12-29 05:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(4, 1, '2026-12-29 05:00:00', '2026-12-29 05:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-27 00:50:29'),
(5, 1, '2026-12-29 05:20:00', '2026-12-29 05:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(6, 1, '2026-12-29 05:40:00', '2026-12-29 06:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(7, 1, '2026-12-29 06:00:00', '2026-12-29 06:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(8, 1, '2026-12-29 06:20:00', '2026-12-29 06:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(9, 1, '2026-12-29 06:40:00', '2026-12-29 07:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(10, 1, '2026-12-29 07:00:00', '2026-12-29 07:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(11, 1, '2026-12-29 07:20:00', '2026-12-29 07:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(12, 1, '2026-12-29 07:40:00', '2026-12-29 08:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(13, 1, '2026-12-29 08:00:00', '2026-12-29 08:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(14, 1, '2026-12-29 08:20:00', '2026-12-29 08:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(15, 1, '2026-12-29 08:40:00', '2026-12-29 09:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(16, 1, '2026-12-29 09:00:00', '2026-12-29 09:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(17, 1, '2026-12-29 09:20:00', '2026-12-29 09:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(18, 1, '2026-12-29 09:40:00', '2026-12-29 10:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(19, 1, '2026-12-29 10:00:00', '2026-12-29 10:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(20, 1, '2026-12-29 10:20:00', '2026-12-29 10:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(21, 1, '2026-12-29 10:40:00', '2026-12-29 11:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(22, 1, '2026-12-29 11:00:00', '2026-12-29 11:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(23, 1, '2026-12-29 11:20:00', '2026-12-29 11:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(24, 1, '2026-12-29 11:40:00', '2026-12-29 12:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(25, 1, '2026-12-29 12:00:00', '2026-12-29 12:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(26, 1, '2026-12-29 12:20:00', '2026-12-29 12:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(27, 1, '2026-12-29 12:40:00', '2026-12-29 13:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(28, 1, '2026-12-29 13:00:00', '2026-12-29 13:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(29, 1, '2026-12-29 13:20:00', '2026-12-29 13:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(30, 1, '2026-12-29 13:40:00', '2026-12-29 14:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(31, 1, '2026-12-29 14:00:00', '2026-12-29 14:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(32, 1, '2026-12-29 14:20:00', '2026-12-29 14:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(33, 1, '2026-12-29 14:40:00', '2026-12-29 15:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(34, 1, '2026-12-29 15:00:00', '2026-12-29 15:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(35, 1, '2026-12-29 15:20:00', '2026-12-29 15:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(36, 1, '2026-12-29 15:40:00', '2026-12-29 16:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(37, 1, '2026-12-29 16:00:00', '2026-12-29 16:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(38, 1, '2026-12-29 16:20:00', '2026-12-29 16:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(39, 1, '2026-12-29 16:40:00', '2026-12-29 17:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(40, 1, '2026-12-29 17:00:00', '2026-12-29 17:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(41, 1, '2026-12-29 17:20:00', '2026-12-29 17:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(42, 1, '2027-01-05 04:00:00', '2027-01-05 04:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(43, 1, '2027-01-05 04:20:00', '2027-01-05 04:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(44, 1, '2027-01-05 04:40:00', '2027-01-05 05:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(45, 1, '2027-01-05 05:00:00', '2027-01-05 05:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(46, 1, '2027-01-05 05:20:00', '2027-01-05 05:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(47, 1, '2027-01-05 05:40:00', '2027-01-05 06:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(48, 1, '2027-01-05 06:00:00', '2027-01-05 06:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(49, 1, '2027-01-05 06:20:00', '2027-01-05 06:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(50, 1, '2027-01-05 06:40:00', '2027-01-05 07:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(51, 1, '2027-01-05 07:00:00', '2027-01-05 07:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(52, 1, '2027-01-05 07:20:00', '2027-01-05 07:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(53, 1, '2027-01-05 07:40:00', '2027-01-05 08:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(54, 1, '2027-01-05 08:00:00', '2027-01-05 08:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(55, 1, '2027-01-05 08:20:00', '2027-01-05 08:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(56, 1, '2027-01-05 08:40:00', '2027-01-05 09:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(57, 1, '2027-01-05 09:00:00', '2027-01-05 09:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(58, 1, '2027-01-05 09:20:00', '2027-01-05 09:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(59, 1, '2027-01-05 09:40:00', '2027-01-05 10:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(60, 1, '2027-01-05 10:00:00', '2027-01-05 10:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(61, 1, '2027-01-05 10:20:00', '2027-01-05 10:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(62, 1, '2027-01-05 10:40:00', '2027-01-05 11:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(63, 1, '2027-01-05 11:00:00', '2027-01-05 11:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(64, 1, '2027-01-05 11:20:00', '2027-01-05 11:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(65, 1, '2027-01-05 11:40:00', '2027-01-05 12:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(66, 1, '2027-01-05 12:00:00', '2027-01-05 12:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(67, 1, '2027-01-05 12:20:00', '2027-01-05 12:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(68, 1, '2027-01-05 12:40:00', '2027-01-05 13:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(69, 1, '2027-01-05 13:00:00', '2027-01-05 13:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(70, 1, '2027-01-05 13:20:00', '2027-01-05 13:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(71, 1, '2027-01-05 13:40:00', '2027-01-05 14:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(72, 1, '2027-01-05 14:00:00', '2027-01-05 14:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(73, 1, '2027-01-05 14:20:00', '2027-01-05 14:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(74, 1, '2027-01-05 14:40:00', '2027-01-05 15:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(75, 1, '2027-01-05 15:00:00', '2027-01-05 15:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(76, 1, '2027-01-05 15:20:00', '2027-01-05 15:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(77, 1, '2027-01-05 15:40:00', '2027-01-05 16:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(78, 1, '2027-01-05 16:00:00', '2027-01-05 16:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(79, 1, '2027-01-05 16:20:00', '2027-01-05 16:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(80, 1, '2027-01-05 16:40:00', '2027-01-05 17:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(81, 1, '2027-01-05 17:00:00', '2027-01-05 17:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(82, 1, '2027-01-05 17:20:00', '2027-01-05 17:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(83, 1, '2027-01-12 04:00:00', '2027-01-12 04:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(84, 1, '2027-01-12 04:20:00', '2027-01-12 04:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(85, 1, '2027-01-12 04:40:00', '2027-01-12 05:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(86, 1, '2027-01-12 05:00:00', '2027-01-12 05:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(87, 1, '2027-01-12 05:20:00', '2027-01-12 05:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(88, 1, '2027-01-12 05:40:00', '2027-01-12 06:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(89, 1, '2027-01-12 06:00:00', '2027-01-12 06:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(90, 1, '2027-01-12 06:20:00', '2027-01-12 06:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(91, 1, '2027-01-12 06:40:00', '2027-01-12 07:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(92, 1, '2027-01-12 07:00:00', '2027-01-12 07:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(93, 1, '2027-01-12 07:20:00', '2027-01-12 07:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(94, 1, '2027-01-12 07:40:00', '2027-01-12 08:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(95, 1, '2027-01-12 08:00:00', '2027-01-12 08:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(96, 1, '2027-01-12 08:20:00', '2027-01-12 08:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(97, 1, '2027-01-12 08:40:00', '2027-01-12 09:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(98, 1, '2027-01-12 09:00:00', '2027-01-12 09:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(99, 1, '2027-01-12 09:20:00', '2027-01-12 09:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(100, 1, '2027-01-12 09:40:00', '2027-01-12 10:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(101, 1, '2027-01-12 10:00:00', '2027-01-12 10:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(102, 1, '2027-01-12 10:20:00', '2027-01-12 10:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(103, 1, '2027-01-12 10:40:00', '2027-01-12 11:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(104, 1, '2027-01-12 11:00:00', '2027-01-12 11:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(105, 1, '2027-01-12 11:20:00', '2027-01-12 11:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(106, 1, '2027-01-12 11:40:00', '2027-01-12 12:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(107, 1, '2027-01-12 12:00:00', '2027-01-12 12:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(108, 1, '2027-01-12 12:20:00', '2027-01-12 12:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(109, 1, '2027-01-12 12:40:00', '2027-01-12 13:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(110, 1, '2027-01-12 13:00:00', '2027-01-12 13:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(111, 1, '2027-01-12 13:20:00', '2027-01-12 13:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(112, 1, '2027-01-12 13:40:00', '2027-01-12 14:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(113, 1, '2027-01-12 14:00:00', '2027-01-12 14:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(114, 1, '2027-01-12 14:20:00', '2027-01-12 14:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(115, 1, '2027-01-12 14:40:00', '2027-01-12 15:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(116, 1, '2027-01-12 15:00:00', '2027-01-12 15:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(117, 1, '2027-01-12 15:20:00', '2027-01-12 15:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(118, 1, '2027-01-12 15:40:00', '2027-01-12 16:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(119, 1, '2027-01-12 16:00:00', '2027-01-12 16:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(120, 1, '2027-01-12 16:20:00', '2027-01-12 16:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(121, 1, '2027-01-12 16:40:00', '2027-01-12 17:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(122, 1, '2027-01-12 17:00:00', '2027-01-12 17:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(123, 1, '2027-01-12 17:20:00', '2027-01-12 17:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(124, 1, '2027-01-19 04:00:00', '2027-01-19 04:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(125, 1, '2027-01-19 04:20:00', '2027-01-19 04:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(126, 1, '2027-01-19 04:40:00', '2027-01-19 05:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(127, 1, '2027-01-19 05:00:00', '2027-01-19 05:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(128, 1, '2027-01-19 05:20:00', '2027-01-19 05:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(129, 1, '2027-01-19 05:40:00', '2027-01-19 06:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(130, 1, '2027-01-19 06:00:00', '2027-01-19 06:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(131, 1, '2027-01-19 06:20:00', '2027-01-19 06:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(132, 1, '2027-01-19 06:40:00', '2027-01-19 07:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(133, 1, '2027-01-19 07:00:00', '2027-01-19 07:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(134, 1, '2027-01-19 07:20:00', '2027-01-19 07:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(135, 1, '2027-01-19 07:40:00', '2027-01-19 08:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(136, 1, '2027-01-19 08:00:00', '2027-01-19 08:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(137, 1, '2027-01-19 08:20:00', '2027-01-19 08:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(138, 1, '2027-01-19 08:40:00', '2027-01-19 09:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(139, 1, '2027-01-19 09:00:00', '2027-01-19 09:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(140, 1, '2027-01-19 09:20:00', '2027-01-19 09:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(141, 1, '2027-01-19 09:40:00', '2027-01-19 10:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(142, 1, '2027-01-19 10:00:00', '2027-01-19 10:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(143, 1, '2027-01-19 10:20:00', '2027-01-19 10:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(144, 1, '2027-01-19 10:40:00', '2027-01-19 11:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(145, 1, '2027-01-19 11:00:00', '2027-01-19 11:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(146, 1, '2027-01-19 11:20:00', '2027-01-19 11:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(147, 1, '2027-01-19 11:40:00', '2027-01-19 12:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(148, 1, '2027-01-19 12:00:00', '2027-01-19 12:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(149, 1, '2027-01-19 12:20:00', '2027-01-19 12:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(150, 1, '2027-01-19 12:40:00', '2027-01-19 13:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(151, 1, '2027-01-19 13:00:00', '2027-01-19 13:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(152, 1, '2027-01-19 13:20:00', '2027-01-19 13:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(153, 1, '2027-01-19 13:40:00', '2027-01-19 14:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(154, 1, '2027-01-19 14:00:00', '2027-01-19 14:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(155, 1, '2027-01-19 14:20:00', '2027-01-19 14:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(156, 1, '2027-01-19 14:40:00', '2027-01-19 15:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(157, 1, '2027-01-19 15:00:00', '2027-01-19 15:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(158, 1, '2027-01-19 15:20:00', '2027-01-19 15:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(159, 1, '2027-01-19 15:40:00', '2027-01-19 16:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(160, 1, '2027-01-19 16:00:00', '2027-01-19 16:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(161, 1, '2027-01-19 16:20:00', '2027-01-19 16:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(162, 1, '2027-01-19 16:40:00', '2027-01-19 17:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(163, 1, '2027-01-19 17:00:00', '2027-01-19 17:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(164, 1, '2027-01-19 17:20:00', '2027-01-19 17:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32');

-- --------------------------------------------------------

--
-- Table structure for table `specialties`
--

CREATE TABLE `specialties` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name_en` varchar(255) NOT NULL,
  `name_bn` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `specialties`
--

INSERT INTO `specialties` (`id`, `name_en`, `name_bn`, `created_at`, `updated_at`) VALUES
(1, 'Medicine', NULL, '2026-12-24 00:36:17', '2026-12-24 00:36:17'),
(2, 'Cardiology', NULL, '2026-12-24 00:36:17', '2026-12-24 00:36:17'),
(3, 'Dermatology', NULL, '2026-12-24 00:36:17', '2026-12-24 00:36:17'),
(4, 'Gynecology', NULL, '2026-12-24 00:36:18', '2026-12-24 00:36:18'),
(5, 'Pediatrics', NULL, '2026-12-24 00:36:18', '2026-12-24 00:36:18'),
(6, 'Orthopedics', NULL, '2026-12-24 00:36:18', '2026-12-24 00:36:18'),
(7, 'ENT', NULL, '2026-12-24 00:36:18', '2026-12-24 00:36:18'),
(8, 'Psychiatry', NULL, '2026-12-24 00:36:18', '2026-12-24 00:36:18');

-- --------------------------------------------------------

--
-- Table structure for table `specialty_symptom`
--

CREATE TABLE `specialty_symptom` (
  `specialty_id` bigint(20) UNSIGNED NOT NULL,
  `symptom_id` bigint(20) UNSIGNED NOT NULL,
  `weight` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `specialty_symptom`
--

INSERT INTO `specialty_symptom` (`specialty_id`, `symptom_id`, `weight`) VALUES
(1, 1, 3),
(1, 2, 3),
(1, 3, 3),
(1, 4, 4),
(1, 5, 1),
(1, 7, 2),
(1, 9, 1),
(1, 10, 2),
(1, 11, 2),
(1, 12, 3),
(1, 15, 1),
(2, 11, 4),
(2, 12, 3),
(3, 5, 5),
(3, 6, 4),
(4, 13, 5),
(5, 1, 1),
(6, 9, 4),
(6, 10, 4),
(7, 2, 1),
(7, 7, 4),
(7, 8, 5),
(8, 14, 4),
(8, 15, 3);

-- --------------------------------------------------------

--
-- Table structure for table `symptoms`
--

CREATE TABLE `symptoms` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name_en` varchar(255) NOT NULL,
  `name_bn` varchar(255) DEFAULT NULL,
  `is_emergency` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `symptoms`
--

INSERT INTO `symptoms` (`id`, `name_en`, `name_bn`, `is_emergency`, `created_at`, `updated_at`) VALUES
(1, 'Fever', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(2, 'Cough', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(3, 'Headache', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(4, 'Stomach pain', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(5, 'Skin rash', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(6, 'Itching', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(7, 'Sore throat', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(8, 'Ear pain', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(9, 'Back pain', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(10, 'Joint pain', NULL, 0, '2026-12-26 22:59:49', '2026-12-26 22:59:49'),
(11, 'Fast heartbeat', NULL, 0, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(12, 'High blood pressure', NULL, 0, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(13, 'Irregular periods', NULL, 0, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(14, 'Low mood', NULL, 0, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(15, 'Trouble sleeping', NULL, 0, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(16, 'Severe chest pain', NULL, 1, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(17, 'Serious trouble breathing', NULL, 1, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(18, 'Fainting', NULL, 1, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(19, 'Heavy bleeding', NULL, 1, '2026-12-26 22:59:50', '2026-12-26 22:59:50'),
(20, 'Sudden weakness on one side', NULL, 1, '2026-12-26 22:59:50', '2026-12-26 22:59:50');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('patient','doctor','admin') NOT NULL DEFAULT 'patient',
  `status` enum('active','suspended') NOT NULL DEFAULT 'active',
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `phone`, `email`, `email_verified_at`, `password`, `role`, `status`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Admin', '0123456789', NULL, NULL, '$2y$12$jj4yIUW8kW8mKc6d2smjkepBpzFIvHqJyw8Hiam05y5sAzHFOmZdi', 'admin', 'active', NULL, '2026-12-24 00:36:17', '2026-12-24 00:36:17'),
(2, 'Test Patient', '01711111111', NULL, NULL, '$2y$12$Sm4h6Z3Ds53d66kQKkH20.GK64vOAQjG1F2FJY98E.4ObELhSVA6O', 'patient', 'active', NULL, '2026-12-24 00:48:56', '2026-12-24 00:48:56'),
(3, 'anika', '01812345678', NULL, NULL, '$2y$12$0yFE0.APWH3Cf6gEcmMtn.FUFOLRroH0.zpUAQdFuZ9PFahNJ7ONa', 'patient', 'active', NULL, '2026-12-26 21:49:23', '2026-12-26 21:49:23'),
(4, 'Azam Ali', '01812345679', NULL, NULL, '$2y$12$wSrI0yi4bZJI1UNsAoOB..01citES.i0dCSs0W3ah4CnjfnTiACUS', 'doctor', 'active', NULL, '2026-12-26 22:23:01', '2026-12-26 22:23:01');

-- --------------------------------------------------------

--
-- Table structure for table `vitals`
--

CREATE TABLE `vitals` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `patient_profile_id` bigint(20) UNSIGNED NOT NULL,
  `type` enum('blood_pressure','glucose','weight','temperature') NOT NULL,
  `value` varchar(50) NOT NULL,
  `unit` varchar(20) NOT NULL,
  `recorded_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `access_logs`
--
ALTER TABLE `access_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `access_logs_user_id_foreign` (`user_id`),
  ADD KEY `access_logs_patient_profile_id_foreign` (`patient_profile_id`);

--
-- Indexes for table `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `appointments_patient_profile_id_foreign` (`patient_profile_id`),
  ADD KEY `appointments_doctor_id_foreign` (`doctor_id`),
  ADD KEY `appointments_slot_id_foreign` (`slot_id`),
  ADD KEY `appointments_booked_by_user_id_foreign` (`booked_by_user_id`),
  ADD KEY `appointments_parent_appointment_id_foreign` (`parent_appointment_id`),
  ADD KEY `appointments_status_index` (`status`);

--
-- Indexes for table `appointment_intakes`
--
ALTER TABLE `appointment_intakes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `appointment_intakes_appointment_id_unique` (`appointment_id`);

--
-- Indexes for table `appointment_status_logs`
--
ALTER TABLE `appointment_status_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `appointment_status_logs_appointment_id_foreign` (`appointment_id`),
  ADD KEY `appointment_status_logs_changed_by_foreign` (`changed_by`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `consultations`
--
ALTER TABLE `consultations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `consultations_appointment_id_unique` (`appointment_id`),
  ADD UNIQUE KEY `consultations_room_id_unique` (`room_id`);

--
-- Indexes for table `doctor_documents`
--
ALTER TABLE `doctor_documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `doctor_documents_doctor_id_foreign` (`doctor_id`),
  ADD KEY `doctor_documents_reviewed_by_foreign` (`reviewed_by`);

--
-- Indexes for table `doctor_profiles`
--
ALTER TABLE `doctor_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `doctor_profiles_user_id_unique` (`user_id`),
  ADD UNIQUE KEY `doctor_profiles_bmdc_no_unique` (`bmdc_no`),
  ADD KEY `doctor_profiles_verification_status_index` (`verification_status`);

--
-- Indexes for table `doctor_schedules`
--
ALTER TABLE `doctor_schedules`
  ADD PRIMARY KEY (`id`),
  ADD KEY `doctor_schedules_doctor_id_foreign` (`doctor_id`);

--
-- Indexes for table `doctor_specialty`
--
ALTER TABLE `doctor_specialty`
  ADD PRIMARY KEY (`doctor_id`,`specialty_id`),
  ADD KEY `doctor_specialty_specialty_id_foreign` (`specialty_id`);

--
-- Indexes for table `emergency_cards`
--
ALTER TABLE `emergency_cards`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `emergency_cards_patient_profile_id_unique` (`patient_profile_id`),
  ADD UNIQUE KEY `emergency_cards_public_code_unique` (`public_code`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `medical_files`
--
ALTER TABLE `medical_files`
  ADD PRIMARY KEY (`id`),
  ADD KEY `medical_files_patient_profile_id_foreign` (`patient_profile_id`),
  ADD KEY `medical_files_appointment_id_foreign` (`appointment_id`),
  ADD KEY `medical_files_uploaded_by_foreign` (`uploaded_by`);

--
-- Indexes for table `medicines`
--
ALTER TABLE `medicines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `medicines_brand_name_index` (`brand_name`),
  ADD KEY `medicines_generic_name_index` (`generic_name`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `messages_appointment_id_foreign` (`appointment_id`),
  ADD KEY `messages_sender_id_foreign` (`sender_id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `patient_allergies`
--
ALTER TABLE `patient_allergies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `patient_allergies_patient_profile_id_foreign` (`patient_profile_id`);

--
-- Indexes for table `patient_profiles`
--
ALTER TABLE `patient_profiles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `patient_profiles_account_user_id_foreign` (`account_user_id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `payments_transaction_id_unique` (`transaction_id`),
  ADD KEY `payments_appointment_id_foreign` (`appointment_id`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indexes for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `prescriptions_consultation_id_version_unique` (`consultation_id`,`version`),
  ADD UNIQUE KEY `prescriptions_verify_code_unique` (`verify_code`);

--
-- Indexes for table `prescription_items`
--
ALTER TABLE `prescription_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `prescription_items_prescription_id_foreign` (`prescription_id`),
  ADD KEY `prescription_items_medicine_id_foreign` (`medicine_id`);

--
-- Indexes for table `record_consents`
--
ALTER TABLE `record_consents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `record_consents_patient_profile_id_foreign` (`patient_profile_id`),
  ADD KEY `record_consents_doctor_id_foreign` (`doctor_id`),
  ADD KEY `record_consents_appointment_id_foreign` (`appointment_id`);

--
-- Indexes for table `refunds`
--
ALTER TABLE `refunds`
  ADD PRIMARY KEY (`id`),
  ADD KEY `refunds_payment_id_foreign` (`payment_id`),
  ADD KEY `refunds_processed_by_foreign` (`processed_by`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `reviews_appointment_id_unique` (`appointment_id`);

--
-- Indexes for table `schedule_exceptions`
--
ALTER TABLE `schedule_exceptions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `schedule_exceptions_doctor_id_foreign` (`doctor_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `slots`
--
ALTER TABLE `slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slots_doctor_id_starts_at_unique` (`doctor_id`,`starts_at`),
  ADD KEY `slots_status_held_until_index` (`status`,`held_until`);

--
-- Indexes for table `specialties`
--
ALTER TABLE `specialties`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `specialties_name_en_unique` (`name_en`);

--
-- Indexes for table `specialty_symptom`
--
ALTER TABLE `specialty_symptom`
  ADD PRIMARY KEY (`specialty_id`,`symptom_id`),
  ADD KEY `specialty_symptom_symptom_id_foreign` (`symptom_id`);

--
-- Indexes for table `symptoms`
--
ALTER TABLE `symptoms`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `symptoms_name_en_unique` (`name_en`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_phone_unique` (`phone`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- Indexes for table `vitals`
--
ALTER TABLE `vitals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `vitals_patient_profile_id_foreign` (`patient_profile_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `access_logs`
--
ALTER TABLE `access_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `appointments`
--
ALTER TABLE `appointments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `appointment_intakes`
--
ALTER TABLE `appointment_intakes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `appointment_status_logs`
--
ALTER TABLE `appointment_status_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `consultations`
--
ALTER TABLE `consultations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `doctor_documents`
--
ALTER TABLE `doctor_documents`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `doctor_profiles`
--
ALTER TABLE `doctor_profiles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `doctor_schedules`
--
ALTER TABLE `doctor_schedules`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `emergency_cards`
--
ALTER TABLE `emergency_cards`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `medical_files`
--
ALTER TABLE `medical_files`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `medicines`
--
ALTER TABLE `medicines`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `patient_allergies`
--
ALTER TABLE `patient_allergies`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `patient_profiles`
--
ALTER TABLE `patient_profiles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `prescriptions`
--
ALTER TABLE `prescriptions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `prescription_items`
--
ALTER TABLE `prescription_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `record_consents`
--
ALTER TABLE `record_consents`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `refunds`
--
ALTER TABLE `refunds`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `schedule_exceptions`
--
ALTER TABLE `schedule_exceptions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `slots`
--
ALTER TABLE `slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=165;

--
-- AUTO_INCREMENT for table `specialties`
--
ALTER TABLE `specialties`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `symptoms`
--
ALTER TABLE `symptoms`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `vitals`
--
ALTER TABLE `vitals`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `access_logs`
--
ALTER TABLE `access_logs`
  ADD CONSTRAINT `access_logs_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`),
  ADD CONSTRAINT `access_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_booked_by_user_id_foreign` FOREIGN KEY (`booked_by_user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `appointments_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`),
  ADD CONSTRAINT `appointments_parent_appointment_id_foreign` FOREIGN KEY (`parent_appointment_id`) REFERENCES `appointments` (`id`),
  ADD CONSTRAINT `appointments_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`),
  ADD CONSTRAINT `appointments_slot_id_foreign` FOREIGN KEY (`slot_id`) REFERENCES `slots` (`id`);

--
-- Constraints for table `appointment_intakes`
--
ALTER TABLE `appointment_intakes`
  ADD CONSTRAINT `appointment_intakes_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`);

--
-- Constraints for table `appointment_status_logs`
--
ALTER TABLE `appointment_status_logs`
  ADD CONSTRAINT `appointment_status_logs_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`),
  ADD CONSTRAINT `appointment_status_logs_changed_by_foreign` FOREIGN KEY (`changed_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `consultations`
--
ALTER TABLE `consultations`
  ADD CONSTRAINT `consultations_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`);

--
-- Constraints for table `doctor_documents`
--
ALTER TABLE `doctor_documents`
  ADD CONSTRAINT `doctor_documents_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`),
  ADD CONSTRAINT `doctor_documents_reviewed_by_foreign` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `doctor_profiles`
--
ALTER TABLE `doctor_profiles`
  ADD CONSTRAINT `doctor_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `doctor_schedules`
--
ALTER TABLE `doctor_schedules`
  ADD CONSTRAINT `doctor_schedules_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`);

--
-- Constraints for table `doctor_specialty`
--
ALTER TABLE `doctor_specialty`
  ADD CONSTRAINT `doctor_specialty_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `doctor_specialty_specialty_id_foreign` FOREIGN KEY (`specialty_id`) REFERENCES `specialties` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `emergency_cards`
--
ALTER TABLE `emergency_cards`
  ADD CONSTRAINT `emergency_cards_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`);

--
-- Constraints for table `medical_files`
--
ALTER TABLE `medical_files`
  ADD CONSTRAINT `medical_files_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`),
  ADD CONSTRAINT `medical_files_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`),
  ADD CONSTRAINT `medical_files_uploaded_by_foreign` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`),
  ADD CONSTRAINT `messages_sender_id_foreign` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `patient_allergies`
--
ALTER TABLE `patient_allergies`
  ADD CONSTRAINT `patient_allergies_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`);

--
-- Constraints for table `patient_profiles`
--
ALTER TABLE `patient_profiles`
  ADD CONSTRAINT `patient_profiles_account_user_id_foreign` FOREIGN KEY (`account_user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`);

--
-- Constraints for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD CONSTRAINT `prescriptions_consultation_id_foreign` FOREIGN KEY (`consultation_id`) REFERENCES `consultations` (`id`);

--
-- Constraints for table `prescription_items`
--
ALTER TABLE `prescription_items`
  ADD CONSTRAINT `prescription_items_medicine_id_foreign` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`),
  ADD CONSTRAINT `prescription_items_prescription_id_foreign` FOREIGN KEY (`prescription_id`) REFERENCES `prescriptions` (`id`);

--
-- Constraints for table `record_consents`
--
ALTER TABLE `record_consents`
  ADD CONSTRAINT `record_consents_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`),
  ADD CONSTRAINT `record_consents_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`),
  ADD CONSTRAINT `record_consents_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`);

--
-- Constraints for table `refunds`
--
ALTER TABLE `refunds`
  ADD CONSTRAINT `refunds_payment_id_foreign` FOREIGN KEY (`payment_id`) REFERENCES `payments` (`id`),
  ADD CONSTRAINT `refunds_processed_by_foreign` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_appointment_id_foreign` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`);

--
-- Constraints for table `schedule_exceptions`
--
ALTER TABLE `schedule_exceptions`
  ADD CONSTRAINT `schedule_exceptions_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`);

--
-- Constraints for table `slots`
--
ALTER TABLE `slots`
  ADD CONSTRAINT `slots_doctor_id_foreign` FOREIGN KEY (`doctor_id`) REFERENCES `doctor_profiles` (`id`);

--
-- Constraints for table `specialty_symptom`
--
ALTER TABLE `specialty_symptom`
  ADD CONSTRAINT `specialty_symptom_specialty_id_foreign` FOREIGN KEY (`specialty_id`) REFERENCES `specialties` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `specialty_symptom_symptom_id_foreign` FOREIGN KEY (`symptom_id`) REFERENCES `symptoms` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `vitals`
--
ALTER TABLE `vitals`
  ADD CONSTRAINT `vitals_patient_profile_id_foreign` FOREIGN KEY (`patient_profile_id`) REFERENCES `patient_profiles` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
