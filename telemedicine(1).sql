-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 30, 2026 at 07:58 AM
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
(1, 2, 1, 4, 3, NULL, 'new', 'expired', 150000, 15, 0, '2026-12-27 00:40:27', '2026-12-27 00:50:29'),
(2, 2, 1, 43, 3, NULL, 'new', 'cancelled', 150000, 15, 0, '2026-12-28 22:02:12', '2026-12-28 22:08:21'),
(3, 3, 1, 44, 3, NULL, 'new', 'cancelled', 150000, 15, 0, '2026-12-28 22:09:13', '2026-12-28 22:10:07'),
(4, 2, 1, 6, 3, NULL, 'new', 'doctor_no_show', 150000, 15, 1, '2026-12-28 23:07:31', '2026-12-29 00:51:51'),
(5, 2, 1, 11, 3, NULL, 'new', 'doctor_no_show', 150000, 15, 0, '2026-12-29 00:53:07', '2026-12-29 22:03:13'),
(6, 2, 1, 43, 3, NULL, 'new', 'completed', 150000, 15, 0, '2026-12-29 22:18:17', '2026-12-29 22:23:39');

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
(1, 1, 'Fever. 104 degree fever', '3', 'napa', '2026-12-27 00:40:27', '2026-12-27 00:40:27'),
(2, 2, 'Back pain. dfqwared', '4', 'napa', '2026-12-28 22:02:12', '2026-12-28 22:02:12'),
(3, 3, 'Cough. dfqwared', '4', 'napa', '2026-12-28 22:09:13', '2026-12-28 22:09:13'),
(4, 4, 'Cough. dfqwared', '4', 'napa', '2026-12-28 23:07:31', '2026-12-28 23:07:31'),
(5, 5, 'Itching. rt', '4', 'napa', '2026-12-29 00:53:07', '2026-12-29 00:53:07'),
(6, 6, 'Cough. dfqwared', '4', 'napa', '2026-12-29 22:18:17', '2026-12-29 22:18:17');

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
(2, 1, 'pending_payment', 'expired', NULL, 'Payment time is over', '2026-12-27 00:50:29', '2026-12-27 00:50:29'),
(3, 2, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-28 22:02:12', '2026-12-28 22:02:12'),
(4, 2, 'pending_payment', 'cancelled', 3, 'Cancelled by the patient', '2026-12-28 22:08:21', '2026-12-28 22:08:21'),
(5, 3, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-28 22:09:13', '2026-12-28 22:09:13'),
(6, 3, 'pending_payment', 'confirmed', NULL, 'Payment received', '2026-12-28 22:09:50', '2026-12-28 22:09:50'),
(7, 3, 'confirmed', 'cancelled', 3, 'Cancelled by the patient', '2026-12-28 22:10:07', '2026-12-28 22:10:07'),
(8, 4, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-28 23:07:31', '2026-12-28 23:07:31'),
(9, 4, 'pending_payment', 'confirmed', NULL, 'Payment received', '2026-12-28 23:07:47', '2026-12-28 23:07:47'),
(10, 4, 'confirmed', 'confirmed', 3, 'Moved from 12 Jan 2027 11:00 AM to 29 Dec 2026 11:40 AM', '2026-12-28 23:11:49', '2026-12-28 23:11:49'),
(11, 4, 'confirmed', 'doctor_no_show', NULL, 'The doctor did not come', '2026-12-29 00:51:51', '2026-12-29 00:51:51'),
(12, 5, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-29 00:53:07', '2026-12-29 00:53:07'),
(13, 5, 'pending_payment', 'confirmed', NULL, 'Payment received', '2026-12-29 00:53:19', '2026-12-29 00:53:19'),
(14, 5, 'confirmed', 'doctor_no_show', NULL, 'The doctor did not come', '2026-12-29 22:03:13', '2026-12-29 22:03:13'),
(15, 6, NULL, 'pending_payment', 3, 'Slot held for payment', '2026-12-29 22:18:17', '2026-12-29 22:18:17'),
(16, 6, 'pending_payment', 'confirmed', NULL, 'Payment received', '2026-12-29 22:18:39', '2026-12-29 22:18:39'),
(17, 6, 'confirmed', 'confirmed', 3, 'Patient joined the visit', '2026-12-29 22:19:18', '2026-12-29 22:19:18'),
(18, 6, 'confirmed', 'confirmed', 4, 'Doctor joined the visit', '2026-12-29 22:20:25', '2026-12-29 22:20:25'),
(19, 6, 'confirmed', 'in_progress', NULL, 'Visit started', '2026-12-29 22:20:25', '2026-12-29 22:20:25'),
(20, 6, 'in_progress', 'completed', 4, 'Visit completed', '2026-12-29 22:23:39', '2026-12-29 22:23:39');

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
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1798604378),
('laravel-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1798604378;', 1798604378),
('laravel-cache-visit:6:doctor', 'a:2:{s:4:\"peer\";s:19:\"ebb6zev0j29my9mmwr1\";s:4:\"mode\";s:4:\"chat\";}', 1798604633),
('laravel-cache-visit:6:patient', 'a:2:{s:4:\"peer\";s:18:\"w7h2amx9zlmy9mqeq7\";s:4:\"mode\";s:4:\"chat\";}', 1798604630),
('laravel-cache-visit:6:signal:doctor', 'a:4:{s:2:\"id\";s:19:\"m75tcr809gomy9mqg0p\";s:2:\"to\";s:18:\"w7h2amx9zlmy9mqeq7\";s:4:\"type\";s:5:\"offer\";s:3:\"sdp\";s:5370:\"v=0\r\no=mozilla...THIS_IS_SDPARTA-99.0 8772835886331418822 0 IN IP4 0.0.0.0\r\ns=-\r\nt=0 0\r\na=sendrecv\r\na=extmap-allow-mixed\r\na=fingerprint:sha-256 9F:BE:5E:B7:A9:E9:B8:D2:F5:6E:AC:0F:DF:AD:C0:D0:5F:04:CC:63:45:2A:C9:23:9A:C3:2F:5F:72:63:F2:EF\r\na=group:BUNDLE 0 1\r\na=ice-options:trickle\r\na=msid-semantic:WMS *\r\nm=audio 63961 UDP/TLS/RTP/SAVPF 109 9 0 8 101\r\nc=IN IP4 122.152.55.20\r\na=candidate:0 1 UDP 2122252543 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 63961 typ host\r\na=candidate:2 1 TCP 2105524479 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 9 typ host tcptype active\r\na=candidate:0 2 UDP 2122252542 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 63962 typ host\r\na=candidate:2 2 TCP 2105524478 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 9 typ host tcptype active\r\na=candidate:1 1 UDP 1686052863 122.152.55.20 63961 typ srflx raddr 0.0.0.0 rport 0\r\na=candidate:1 2 UDP 1686052862 122.152.55.20 63962 typ srflx raddr 0.0.0.0 rport 0\r\na=sendrecv\r\na=end-of-candidates\r\na=extmap:1 urn:ietf:params:rtp-hdrext:ssrc-audio-level\r\na=extmap:2/recvonly urn:ietf:params:rtp-hdrext:csrc-audio-level\r\na=extmap:3 urn:ietf:params:rtp-hdrext:sdes:mid\r\na=extmap:7 http://www.ietf.org/id/draft-holmer-rmcat-transport-wide-cc-extensions-01\r\na=fmtp:109 maxplaybackrate=48000;stereo=1;useinbandfec=1\r\na=fmtp:101 0-15\r\na=ice-pwd:f8218b335d7f16ca13f6fce0c46da859\r\na=ice-ufrag:dda19c5b\r\na=mid:0\r\na=msid:- {06397a82-aa15-4781-af34-98f7929d5ace}\r\na=rtcp:63962 IN IP4 122.152.55.20\r\na=rtcp-fb:109 transport-cc\r\na=rtcp-fb:9 transport-cc\r\na=rtcp-fb:0 transport-cc\r\na=rtcp-fb:8 transport-cc\r\na=rtcp-mux\r\na=rtpmap:109 opus/48000/2\r\na=rtpmap:9 G722/8000/1\r\na=rtpmap:0 PCMU/8000\r\na=rtpmap:8 PCMA/8000\r\na=rtpmap:101 telephone-event/8000\r\na=setup:actpass\r\na=ssrc:2250506753 cname:{689adb02-140c-4320-8f83-5248b05a60f3}\r\nm=video 63963 UDP/TLS/RTP/SAVPF 120 124 121 125 126 127 97 98 105 106 103 104 99 100 123 122 119\r\nc=IN IP4 122.152.55.20\r\na=candidate:0 1 UDP 2122252543 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 63963 typ host\r\na=candidate:2 1 TCP 2105524479 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 9 typ host tcptype active\r\na=candidate:0 2 UDP 2122252542 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 63964 typ host\r\na=candidate:2 2 TCP 2105524478 fc20136b-3a37-4bc4-8e79-3808994c5b8c.local 9 typ host tcptype active\r\na=candidate:1 1 UDP 1686052863 122.152.55.20 63963 typ srflx raddr 0.0.0.0 rport 0\r\na=candidate:1 2 UDP 1686052862 122.152.55.20 63964 typ srflx raddr 0.0.0.0 rport 0\r\na=sendrecv\r\na=end-of-candidates\r\na=extmap:3 urn:ietf:params:rtp-hdrext:sdes:mid\r\na=extmap:4 http://www.webrtc.org/experiments/rtp-hdrext/abs-send-time\r\na=extmap:5 urn:ietf:params:rtp-hdrext:toffset\r\na=extmap:6/recvonly http://www.webrtc.org/experiments/rtp-hdrext/playout-delay\r\na=extmap:7 http://www.ietf.org/id/draft-holmer-rmcat-transport-wide-cc-extensions-01\r\na=extmap:8 urn:3gpp:video-orientation\r\na=extmap:9/recvonly https://aomediacodec.github.io/av1-rtp-spec/#dependency-descriptor-rtp-header-extension\r\na=fmtp:126 profile-level-id=42e01f;level-asymmetry-allowed=1;packetization-mode=1\r\na=fmtp:97 profile-level-id=42e01f;level-asymmetry-allowed=1\r\na=fmtp:105 profile-level-id=42001f;level-asymmetry-allowed=1;packetization-mode=1\r\na=fmtp:103 profile-level-id=42001f;level-asymmetry-allowed=1\r\na=fmtp:99 profile=0;level-idx=9;tier=0\r\na=fmtp:120 max-fs=12288;max-fr=60\r\na=fmtp:124 apt=120\r\na=fmtp:121 max-fs=12288;max-fr=60\r\na=fmtp:125 apt=121\r\na=fmtp:127 apt=126\r\na=fmtp:98 apt=97\r\na=fmtp:106 apt=105\r\na=fmtp:104 apt=103\r\na=fmtp:100 apt=99\r\na=fmtp:119 apt=122\r\na=ice-pwd:f8218b335d7f16ca13f6fce0c46da859\r\na=ice-ufrag:dda19c5b\r\na=mid:1\r\na=msid:- {2796ac3f-c6dc-49e0-978a-717b4c0c4d38}\r\na=rtcp:63964 IN IP4 122.152.55.20\r\na=rtcp-fb:120 nack\r\na=rtcp-fb:120 nack pli\r\na=rtcp-fb:120 ccm fir\r\na=rtcp-fb:120 goog-remb\r\na=rtcp-fb:120 transport-cc\r\na=rtcp-fb:121 nack\r\na=rtcp-fb:121 nack pli\r\na=rtcp-fb:121 ccm fir\r\na=rtcp-fb:121 goog-remb\r\na=rtcp-fb:121 transport-cc\r\na=rtcp-fb:126 nack\r\na=rtcp-fb:126 nack pli\r\na=rtcp-fb:126 ccm fir\r\na=rtcp-fb:126 goog-remb\r\na=rtcp-fb:126 transport-cc\r\na=rtcp-fb:97 nack\r\na=rtcp-fb:97 nack pli\r\na=rtcp-fb:97 ccm fir\r\na=rtcp-fb:97 goog-remb\r\na=rtcp-fb:97 transport-cc\r\na=rtcp-fb:105 nack\r\na=rtcp-fb:105 nack pli\r\na=rtcp-fb:105 ccm fir\r\na=rtcp-fb:105 goog-remb\r\na=rtcp-fb:105 transport-cc\r\na=rtcp-fb:103 nack\r\na=rtcp-fb:103 nack pli\r\na=rtcp-fb:103 ccm fir\r\na=rtcp-fb:103 goog-remb\r\na=rtcp-fb:103 transport-cc\r\na=rtcp-fb:99 nack\r\na=rtcp-fb:99 nack pli\r\na=rtcp-fb:99 ccm fir\r\na=rtcp-fb:99 goog-remb\r\na=rtcp-fb:99 transport-cc\r\na=rtcp-fb:123 nack\r\na=rtcp-fb:123 nack pli\r\na=rtcp-fb:123 ccm fir\r\na=rtcp-fb:123 goog-remb\r\na=rtcp-fb:123 transport-cc\r\na=rtcp-fb:122 nack\r\na=rtcp-fb:122 nack pli\r\na=rtcp-fb:122 ccm fir\r\na=rtcp-fb:122 goog-remb\r\na=rtcp-fb:122 transport-cc\r\na=rtcp-mux\r\na=rtcp-rsize\r\na=rtpmap:120 VP8/90000\r\na=rtpmap:124 rtx/90000\r\na=rtpmap:121 VP9/90000\r\na=rtpmap:125 rtx/90000\r\na=rtpmap:126 H264/90000\r\na=rtpmap:127 rtx/90000\r\na=rtpmap:97 H264/90000\r\na=rtpmap:98 rtx/90000\r\na=rtpmap:105 H264/90000\r\na=rtpmap:106 rtx/90000\r\na=rtpmap:103 H264/90000\r\na=rtpmap:104 rtx/90000\r\na=rtpmap:99 AV1/90000\r\na=rtpmap:100 rtx/90000\r\na=rtpmap:123 ulpfec/90000\r\na=rtpmap:122 red/90000\r\na=rtpmap:119 rtx/90000\r\na=setup:actpass\r\na=ssrc:3795242105 cname:{689adb02-140c-4320-8f83-5248b05a60f3}\r\na=ssrc:3116513776 cname:{689adb02-140c-4320-8f83-5248b05a60f3}\r\na=ssrc-group:FID 3795242105 3116513776\";}', 1798608193),
('laravel-cache-visit:6:signal:patient', 'a:4:{s:2:\"id\";s:19:\"m75tcr809gomy9mqg0p\";s:2:\"to\";s:19:\"ebb6zev0j29my9mmwr1\";s:4:\"type\";s:6:\"answer\";s:3:\"sdp\";s:4010:\"v=0\r\no=- 4446655055673658502 2 IN IP4 127.0.0.1\r\ns=-\r\nt=0 0\r\na=group:BUNDLE 0 1\r\na=extmap-allow-mixed\r\na=msid-semantic: WMS\r\nm=audio 56421 UDP/TLS/RTP/SAVPF 109 9 0 8 101\r\nc=IN IP4 122.152.55.20\r\na=rtcp:9 IN IP4 0.0.0.0\r\na=candidate:47507587 1 udp 2113937151 fb92e04c-82d8-444d-93aa-493a0421bb67.local 56421 typ host generation 0 network-cost 999\r\na=candidate:1825423794 1 udp 1677729535 122.152.55.20 56421 typ srflx raddr 0.0.0.0 rport 0 generation 0 network-cost 999\r\na=ice-ufrag:Na7u\r\na=ice-pwd:Yg9uSZ6uuhAVy0pbtdHscg4Q\r\na=ice-options:trickle\r\na=fingerprint:sha-256 AE:56:F4:46:E3:14:1A:8C:AD:33:F8:BD:2E:18:54:4F:57:A8:AE:60:55:BE:E2:25:2E:7E:3B:9D:DB:DA:A7:ED\r\na=setup:active\r\na=mid:0\r\na=extmap:1 urn:ietf:params:rtp-hdrext:ssrc-audio-level\r\na=extmap:7 http://www.ietf.org/id/draft-holmer-rmcat-transport-wide-cc-extensions-01\r\na=extmap:3 urn:ietf:params:rtp-hdrext:sdes:mid\r\na=sendrecv\r\na=msid:- ea1e07d8-5b92-4398-95ca-37667678a752\r\na=rtcp-mux\r\na=rtpmap:109 opus/48000/2\r\na=rtcp-fb:109 transport-cc\r\na=fmtp:109 minptime=10;useinbandfec=1\r\na=rtpmap:9 G722/8000\r\na=rtpmap:0 PCMU/8000\r\na=rtpmap:8 PCMA/8000\r\na=rtpmap:101 telephone-event/8000\r\na=ssrc:3532162599 cname:6lDq2l24XIMP3o5h\r\nm=video 9 UDP/TLS/RTP/SAVPF 120 124 121 125 126 127 97 98 105 106 103 104 99 100 123 122 119\r\nc=IN IP4 0.0.0.0\r\na=rtcp:9 IN IP4 0.0.0.0\r\na=ice-ufrag:Na7u\r\na=ice-pwd:Yg9uSZ6uuhAVy0pbtdHscg4Q\r\na=ice-options:trickle\r\na=fingerprint:sha-256 AE:56:F4:46:E3:14:1A:8C:AD:33:F8:BD:2E:18:54:4F:57:A8:AE:60:55:BE:E2:25:2E:7E:3B:9D:DB:DA:A7:ED\r\na=setup:active\r\na=mid:1\r\na=extmap:5 urn:ietf:params:rtp-hdrext:toffset\r\na=extmap:4 http://www.webrtc.org/experiments/rtp-hdrext/abs-send-time\r\na=extmap:8 urn:3gpp:video-orientation\r\na=extmap:7 http://www.ietf.org/id/draft-holmer-rmcat-transport-wide-cc-extensions-01\r\na=extmap:6 http://www.webrtc.org/experiments/rtp-hdrext/playout-delay\r\na=extmap:3 urn:ietf:params:rtp-hdrext:sdes:mid\r\na=extmap:9 https://aomediacodec.github.io/av1-rtp-spec/#dependency-descriptor-rtp-header-extension\r\na=sendrecv\r\na=msid:- da0f65e6-5882-4766-ac51-05666f47a4c0\r\na=rtcp-mux\r\na=rtcp-rsize\r\na=rtpmap:120 VP8/90000\r\na=rtcp-fb:120 goog-remb\r\na=rtcp-fb:120 transport-cc\r\na=rtcp-fb:120 ccm fir\r\na=rtcp-fb:120 nack\r\na=rtcp-fb:120 nack pli\r\na=rtpmap:124 rtx/90000\r\na=fmtp:124 apt=120\r\na=rtpmap:121 VP9/90000\r\na=rtcp-fb:121 goog-remb\r\na=rtcp-fb:121 transport-cc\r\na=rtcp-fb:121 ccm fir\r\na=rtcp-fb:121 nack\r\na=rtcp-fb:121 nack pli\r\na=fmtp:121 profile-id=0\r\na=rtpmap:125 rtx/90000\r\na=fmtp:125 apt=121\r\na=rtpmap:126 H264/90000\r\na=rtcp-fb:126 goog-remb\r\na=rtcp-fb:126 transport-cc\r\na=rtcp-fb:126 ccm fir\r\na=rtcp-fb:126 nack\r\na=rtcp-fb:126 nack pli\r\na=fmtp:126 level-asymmetry-allowed=1;packetization-mode=1;profile-level-id=42e01f\r\na=rtpmap:127 rtx/90000\r\na=fmtp:127 apt=126\r\na=rtpmap:97 H264/90000\r\na=rtcp-fb:97 goog-remb\r\na=rtcp-fb:97 transport-cc\r\na=rtcp-fb:97 ccm fir\r\na=rtcp-fb:97 nack\r\na=rtcp-fb:97 nack pli\r\na=fmtp:97 level-asymmetry-allowed=1;packetization-mode=0;profile-level-id=42e01f\r\na=rtpmap:98 rtx/90000\r\na=fmtp:98 apt=97\r\na=rtpmap:105 H264/90000\r\na=rtcp-fb:105 goog-remb\r\na=rtcp-fb:105 transport-cc\r\na=rtcp-fb:105 ccm fir\r\na=rtcp-fb:105 nack\r\na=rtcp-fb:105 nack pli\r\na=fmtp:105 level-asymmetry-allowed=1;packetization-mode=1;profile-level-id=42001f\r\na=rtpmap:106 rtx/90000\r\na=fmtp:106 apt=105\r\na=rtpmap:103 H264/90000\r\na=rtcp-fb:103 goog-remb\r\na=rtcp-fb:103 transport-cc\r\na=rtcp-fb:103 ccm fir\r\na=rtcp-fb:103 nack\r\na=rtcp-fb:103 nack pli\r\na=fmtp:103 level-asymmetry-allowed=1;packetization-mode=0;profile-level-id=42001f\r\na=rtpmap:104 rtx/90000\r\na=fmtp:104 apt=103\r\na=rtpmap:99 AV1/90000\r\na=rtcp-fb:99 goog-remb\r\na=rtcp-fb:99 transport-cc\r\na=rtcp-fb:99 ccm fir\r\na=rtcp-fb:99 nack\r\na=rtcp-fb:99 nack pli\r\na=fmtp:99 level-idx=5;profile=0;tier=0\r\na=rtpmap:100 rtx/90000\r\na=fmtp:100 apt=99\r\na=rtpmap:123 ulpfec/90000\r\na=rtpmap:122 red/90000\r\na=rtpmap:119 rtx/90000\r\na=fmtp:119 apt=122\r\na=ssrc-group:FID 238407442 1484825038\r\na=ssrc:238407442 cname:6lDq2l24XIMP3o5h\r\na=ssrc:1484825038 cname:6lDq2l24XIMP3o5h\";}', 1798608197);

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

--
-- Dumping data for table `consultations`
--

INSERT INTO `consultations` (`id`, `appointment_id`, `room_id`, `started_at`, `ended_at`, `notes`, `diagnosis`, `advice`, `created_at`, `updated_at`) VALUES
(1, 6, '2a779213-6cd2-4288-9624-a148085ee9e8', '2026-12-30 04:20:25', '2026-12-30 04:23:39', 'eyJpdiI6InA5WDBvanZLWHhFOTAxcGNKcVkxbFE9PSIsInZhbHVlIjoiTVpLZUQrcFR5ZzFxeExXdlhmbStjUT09IiwibWFjIjoiNmIzYjg4MDQxMjZhYTc4ODRiNGRkNzFlZWE0YTZiZGY3NDE2ZmZjNjI4OTg0MzVjZGI3ZDlhYTNkMzU0ZGU5NyIsInRhZyI6IiJ9', 'eyJpdiI6InlPMkxQRUJ6OGE5dmNGblZDenFFR1E9PSIsInZhbHVlIjoib0dFNm9kenpaWmhycUlGVzROMzlUUT09IiwibWFjIjoiNWE2MWI2ZmUyNWU1YjU0YzdjN2JjZWNhNTk2ZTQ3MjMyZDc2MDJkZWIxODAwNTA1MDRlMzAwYmNlYTNkZjhmNSIsInRhZyI6IiJ9', '4', '2026-12-29 22:19:18', '2026-12-29 22:23:39');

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

--
-- Dumping data for table `medicines`
--

INSERT INTO `medicines` (`id`, `brand_name`, `generic_name`, `strength`, `form`, `created_at`, `updated_at`) VALUES
(1, 'Napa', 'Paracetamol', '500 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(2, 'Napa Extra', 'Paracetamol + Caffeine', '500 mg + 65 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(3, 'Ace', 'Paracetamol', '500 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(4, 'Seclo', 'Omeprazole', '20 mg', 'Capsule', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(5, 'Losectil', 'Omeprazole', '20 mg', 'Capsule', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(6, 'Moxacil', 'Amoxicillin', '500 mg', 'Capsule', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(7, 'Fexo', 'Fexofenadine', '120 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(8, 'Monas', 'Montelukast', '10 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37'),
(9, 'Comet', 'Metformin', '500 mg', 'Tablet', '2026-12-28 22:30:37', '2026-12-28 22:30:37');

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

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`id`, `appointment_id`, `sender_id`, `body`, `attachment_path`, `read_at`, `created_at`, `updated_at`) VALUES
(1, 6, 3, 'erwrt4', NULL, '2026-12-30 04:20:26', '2026-12-29 22:19:55', '2026-12-29 22:20:26'),
(2, 6, 4, 'uyiytir', NULL, '2026-12-30 04:21:28', '2026-12-29 22:21:26', '2026-12-29 22:21:28');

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

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `appointment_id`, `gateway`, `transaction_id`, `amount`, `status`, `verified_at`, `gateway_response`, `created_at`, `updated_at`) VALUES
(1, 2, 'sslcommerz', 'TM01MAZZD41TZAKJWP2DJMPSNCCJ', 150000, 'failed', NULL, NULL, '2026-12-28 22:02:16', '2026-12-28 22:02:19'),
(2, 2, 'sslcommerz', 'TM01MAZZDK6RHCN498Z12N4BTFFF', 150000, 'failed', NULL, NULL, '2026-12-28 22:02:32', '2026-12-28 22:02:32'),
(3, 2, 'sslcommerz', 'TM01MAZZNNMEM9GTRPZDYZHQZDSD', 150000, 'initiated', NULL, NULL, '2026-12-28 22:06:56', '2026-12-28 22:06:56'),
(4, 3, 'sslcommerz', 'TM01MAZZTE0P3GMFER1F54T3PADF', 150000, 'paid', '2026-12-29 04:09:50', '{\"status\":\"VALID\",\"tran_date\":\"2026-12-29 04:09:34\",\"val_id\":\"261229409V6B33328CE162F\",\"amount\":\"1500.00\",\"bank_tran_id\":\"261229409E6B33328CE156B\",\"card_type\":\"BKASH-BKash\",\"risk_title\":\"Safe\",\"risk_level\":\"0\"}', '2026-12-28 22:09:32', '2026-12-28 22:09:50'),
(5, 4, 'sslcommerz', 'TM01MB034MYJSB64XAD50PNACQT9', 150000, 'paid', '2026-12-29 05:07:47', '{\"status\":\"VALID\",\"tran_date\":\"2026-12-29 05:07:35\",\"val_id\":\"261229507V6B334021D5A14\",\"amount\":\"1500.00\",\"bank_tran_id\":\"261229507E6B334021D5923\",\"card_type\":\"BKASH-BKash\",\"risk_title\":\"Safe\",\"risk_level\":\"0\"}', '2026-12-28 23:07:33', '2026-12-28 23:07:47'),
(6, 5, 'sslcommerz', 'TM01MB0960TMQK6SSBFBDW3G25ET', 150000, 'paid', '2026-12-29 06:53:19', '{\"status\":\"VALID\",\"tran_date\":\"2026-12-29 06:53:11\",\"val_id\":\"261229653V6B3358DE12681\",\"amount\":\"1500.00\",\"bank_tran_id\":\"261229653E6B3358DE125DA\",\"card_type\":\"BKASH-BKash\",\"risk_title\":\"Safe\",\"risk_level\":\"0\"}', '2026-12-29 00:53:09', '2026-12-29 00:53:19'),
(7, 6, 'sslcommerz', 'TM01MB2JQ7T82RQ2HTX0SR7X6ZM4', 150000, 'paid', '2026-12-30 04:18:39', '{\"status\":\"VALID\",\"tran_date\":\"2026-12-30 04:18:22\",\"val_id\":\"261230418V6B34861D625D8\",\"amount\":\"1500.00\",\"bank_tran_id\":\"261230418E6B34861D624CE\",\"card_type\":\"BKASH-BKash\",\"risk_title\":\"Safe\",\"risk_level\":\"0\"}', '2026-12-29 22:18:20', '2026-12-29 22:18:39');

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
(8, 'App\\Models\\User', 3, 'web', '557990b51febb75ab5fa08bb7232892419555cb15fca8ed19aba4e87b1cd7046', '[\"*\"]', '2026-12-27 00:50:29', NULL, '2026-12-26 23:58:29', '2026-12-27 00:50:29'),
(10, 'App\\Models\\User', 3, 'web', '2e208324a580bc1df736cfd2f2d66f39d758e292acdf4708b238425555e4c8d8', '[\"*\"]', '2026-12-29 22:23:39', NULL, '2026-12-28 21:54:11', '2026-12-29 22:23:39'),
(11, 'App\\Models\\User', 4, 'web', '39c8cc887dece019d3d002d50b4abc6f85a950e5b04fd0a00109f8a21a73c915', '[\"*\"]', '2026-12-30 00:39:44', NULL, '2026-12-28 23:08:23', '2026-12-30 00:39:44');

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

--
-- Dumping data for table `refunds`
--

INSERT INTO `refunds` (`id`, `payment_id`, `amount`, `reason`, `status`, `processed_by`, `created_at`, `updated_at`) VALUES
(1, 4, 150000, 'Cancelled by the patient', 'processed', 1, '2026-12-28 22:10:07', '2026-12-28 23:06:55'),
(2, 5, 150000, 'The doctor did not come', 'requested', NULL, '2026-12-29 00:51:51', '2026-12-29 00:51:51'),
(3, 6, 150000, 'The doctor did not come', 'requested', NULL, '2026-12-29 22:03:13', '2026-12-29 22:03:13');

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
(4, 1, '2026-12-29 05:42:54', '2026-12-29 06:12:54', 'open', NULL, '2026-12-26 23:57:32', '2026-12-27 00:50:29'),
(5, 1, '2026-12-29 05:20:00', '2026-12-29 05:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(6, 1, '2026-12-29 05:40:00', '2026-12-29 06:00:00', 'booked', NULL, '2026-12-26 23:57:32', '2026-12-28 23:11:49'),
(7, 1, '2026-12-29 06:00:00', '2026-12-29 06:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(8, 1, '2026-12-29 06:20:00', '2026-12-29 06:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(9, 1, '2026-12-29 06:40:00', '2026-12-29 07:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(10, 1, '2026-12-29 07:00:00', '2026-12-29 07:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(11, 1, '2026-12-29 07:20:00', '2026-12-29 07:40:00', 'booked', NULL, '2026-12-26 23:57:32', '2026-12-29 00:53:19'),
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
(43, 1, '2026-12-30 04:19:05', '2026-12-30 06:19:05', 'booked', NULL, '2026-12-26 23:57:32', '2026-12-29 22:19:05'),
(44, 1, '2027-01-05 04:40:00', '2027-01-05 05:00:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-28 22:10:07'),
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
(86, 1, '2027-01-12 05:00:00', '2027-01-12 05:20:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-28 23:11:49'),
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
(164, 1, '2027-01-19 17:20:00', '2027-01-19 17:40:00', 'open', NULL, '2026-12-26 23:57:32', '2026-12-26 23:57:32'),
(165, 1, '2027-01-26 04:00:00', '2027-01-26 04:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(166, 1, '2027-01-26 04:20:00', '2027-01-26 04:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(167, 1, '2027-01-26 04:40:00', '2027-01-26 05:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(168, 1, '2027-01-26 05:00:00', '2027-01-26 05:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(169, 1, '2027-01-26 05:20:00', '2027-01-26 05:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(170, 1, '2027-01-26 05:40:00', '2027-01-26 06:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(171, 1, '2027-01-26 06:00:00', '2027-01-26 06:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(172, 1, '2027-01-26 06:20:00', '2027-01-26 06:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(173, 1, '2027-01-26 06:40:00', '2027-01-26 07:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(174, 1, '2027-01-26 07:00:00', '2027-01-26 07:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(175, 1, '2027-01-26 07:20:00', '2027-01-26 07:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(176, 1, '2027-01-26 07:40:00', '2027-01-26 08:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(177, 1, '2027-01-26 08:00:00', '2027-01-26 08:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(178, 1, '2027-01-26 08:20:00', '2027-01-26 08:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(179, 1, '2027-01-26 08:40:00', '2027-01-26 09:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(180, 1, '2027-01-26 09:00:00', '2027-01-26 09:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(181, 1, '2027-01-26 09:20:00', '2027-01-26 09:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(182, 1, '2027-01-26 09:40:00', '2027-01-26 10:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(183, 1, '2027-01-26 10:00:00', '2027-01-26 10:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(184, 1, '2027-01-26 10:20:00', '2027-01-26 10:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(185, 1, '2027-01-26 10:40:00', '2027-01-26 11:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(186, 1, '2027-01-26 11:00:00', '2027-01-26 11:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(187, 1, '2027-01-26 11:20:00', '2027-01-26 11:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(188, 1, '2027-01-26 11:40:00', '2027-01-26 12:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(189, 1, '2027-01-26 12:00:00', '2027-01-26 12:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(190, 1, '2027-01-26 12:20:00', '2027-01-26 12:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(191, 1, '2027-01-26 12:40:00', '2027-01-26 13:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(192, 1, '2027-01-26 13:00:00', '2027-01-26 13:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(193, 1, '2027-01-26 13:20:00', '2027-01-26 13:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(194, 1, '2027-01-26 13:40:00', '2027-01-26 14:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(195, 1, '2027-01-26 14:00:00', '2027-01-26 14:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(196, 1, '2027-01-26 14:20:00', '2027-01-26 14:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(197, 1, '2027-01-26 14:40:00', '2027-01-26 15:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(198, 1, '2027-01-26 15:00:00', '2027-01-26 15:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(199, 1, '2027-01-26 15:20:00', '2027-01-26 15:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(200, 1, '2027-01-26 15:40:00', '2027-01-26 16:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(201, 1, '2027-01-26 16:00:00', '2027-01-26 16:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(202, 1, '2027-01-26 16:20:00', '2027-01-26 16:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(203, 1, '2027-01-26 16:40:00', '2027-01-26 17:00:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(204, 1, '2027-01-26 17:00:00', '2027-01-26 17:20:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22'),
(205, 1, '2027-01-26 17:20:00', '2027-01-26 17:40:00', 'open', NULL, '2026-12-28 22:08:22', '2026-12-28 22:08:22');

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `appointment_intakes`
--
ALTER TABLE `appointment_intakes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `appointment_status_logs`
--
ALTER TABLE `appointment_status_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `consultations`
--
ALTER TABLE `consultations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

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
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=206;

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
