# 07 · Jadwal & Tracker

Jadwal sudah digeser 2 minggu (keputusan 6 Nov). Alur TA Unhas: judul ACC → referensi ACC → alat & data → paper Seminar Hasil → skripsi → Seminar Tutup.

## Roadmap 5 tahap

| # | Tahap | Output | Target | Status |
|---|---|---|---|---|
| 1 | Pengajuan judul | Judul ACC | 22 Sep 2026 | ✅ Selesai |
| 2 | Pengajuan referensi | 15 referensi ACC | 13 Okt 2026 | ✅ Selesai |
| 3 | Pembuatan alat & pengambilan data | Plant jalan + dataset PSO | 20 Okt 2026 – 22 Feb 2027 | 🔵 Berjalan |
| 4 | Paper → **Seminar Hasil** | Paper semhas + presentasi | 23 Feb – **16 Mar 2027** | ⚪ (draft awal sudah dimulai) |
| 5 | Skripsi → **Seminar Tutup** | Naskah BAB 1–5 | 17 Mar – **20 Apr 2027** | ⚪ |

## Rencana Tahap 3 (versi 20 Nov) vs realisasi

| Rencana | Tanggal rencana | Realisasi per 11 Des |
|---|---|---|
| Level setimbang | 21–24 Nov | ✅ R7 11 Des (terlambat ±2,5 minggu karena kalibrasi & cap) |
| I/O & serial | 24–30 Nov | Sebagian: serial lolos, R5 lolos; **RTT belum** |
| Karakterisasi pompa ulang | 8–14 Des | Duty–level dari R6/R7 ✅; deadzone di head aktual dapat dicek dari data R8 |
| **Identifikasi plant (R8)** | 15–21 Des | ⏭️ Berikutnya |
| Buffer | 22–28 Des | Dipakai untuk mengejar keterlambatan |
| Kode PSO + dry-run | 29 Des – 4 Jan | Belum |
| Safety guard | 5–10 Jan | ✅ Sudah lolos 8 Des (lebih cepat) |
| **ACC pembimbing** | 11 Jan | Log C1–C4 siap diajukan kapan saja |
| Pilot PSO (N 5, M 5) | 12–18 Jan | Belum |
| PSO penuh 3 run | 19 Jan – 8 Feb | Belum |
| Pengujian akhir | 9–15 Feb | Belum |
| Analisis | 16–22 Feb | Belum |

Saran: karena safety guard sudah selesai, ajukan ACC pembimbing lebih awal (bersamaan dengan hasil R8) supaya waktu yang hilang di kalibrasi tertutup.

## Status tracker (Notion "Progres Tugas Akhir", 11 Des)

| Aktivitas | Status |
|---|---|
| Pengajuan judul; referensi; BOM | ✅ Selesai |
| Simulasi awal PSO-PID MATLAB/Simulink (model umum) | ✅ Selesai |
| Konfirmasi pesanan tangki; pengadaan komponen | ✅ Selesai |
| Perakitan mekanik (R1–R3) | ✅ Selesai |
| Kalibrasi sensor (R4) | ✅ Selesai |
| Verifikasi cap orifice (uji kuras) | ✅ Selesai |
| Putuskan letak eksekusi PID | ✅ Selesai |
| Firmware v2 + safety guard; uji C1–C4 | ✅ Selesai |
| R5 noise pompa hidup | ✅ Selesai |
| Uji level setimbang R7 + cap final R6 + batas duty | ✅ Selesai |
| Finalisasi spesifikasi plant | 🔵 Berjalan (sisa: fitness #8, lokasi #10) |
| Perakitan elektrik | 🔵 Berjalan |
| Firmware Arduino (PID Ts tetap belum) | 🔵 Berjalan |
| Uji fungsi dasar I/O (RTT, sweep PWM) | 🔵 Berjalan |
| Karakterisasi pompa + RTT/packet loss | 🔵 Berjalan (sisa RTT) |
| Draft paper Semhas & skripsi | 🔵 Berjalan |
| **Step response open-loop + fit model (= R8)** | ⏭️ Berikutnya |
| Update model Simulink parameter riil (D1) | Belum |
| PID Arduino vs plant simulasi (D2, PIL) | Belum |
| Kode PSO + fitness + dry-run (D3) | Belum |
| 🔒 ACC pembimbing safety guard | Belum (log siap) |
| Pilot PSO; PSO penuh 3 run | Belum |
| Pengujian akhir; analisis | Belum |
| Paper semhas; slide; Seminar Hasil 16 Mar 2027 | Belum |
| Skripsi BAB 1–5; similarity; Seminar Tutup 20 Apr 2027 | Belum |

## Riwayat singkat (log diskusi)

| Tanggal | Peristiwa |
|---|---|
| 22–23 Sep | Judul ACC |
| 13 Okt | 15 referensi ACC |
| 20 Okt | Spesifikasi plant & BOM (Rp1.808.200); simulasi PSO-PID awal jalan |
| 5 Nov | Tangki datang (bulkhead & valve terpasang); mulai draft paper |
| 6 Nov | Karakterisasi pompa; PID diputuskan di Arduino; jadwal digeser 2 minggu |
| 10 Nov | ZN dihapus; cap orifice terpasang; rentang 0–20 cm |
| 12 Nov | Firmware v1; kalibrasi awal 10 titik; uji kuras T1; setpoint uji 5/10/15/20 |
| 13 Nov | Uji kuras T2 valid; uji bocor valve; step PSO dikunci 10 → 15 |
| 14–17 Nov | Kerangka kayu dirakit (16 Nov), ukuran aktual (R1) |
| 19 Nov | Perakitan plant selesai, skematik & model 3D |
| 20 Nov | Firmware v2/v2.1; kalibrasi_sensor.m & logger_plant.m; uji komunikasi |
| 21 Nov | v2.2 → v2.3 terpasang |
| 23–24 Nov | Plant ke lantai; kalibrasi T2 gagal; kondisi standar AC 20 °C |
| 3 Des | Akar masalah sensor ditemukan (selang terlalu dalam); R4 T2 sah |
| 4 Des | Selang T1 diperbaiki; kalibrasi T1 gagal verifikasi |
| 7 Des | R4 T1 sah (teknik ketuk); R5 lolos; C1, C2, C4 lolos |
| 8 Des | R3 selesai (overflow); L 24 / M 23; C3 lolos → C1–C4 11/11; R6 cap Ø4,0 gagal |
| 9 Des | R6 ulang Ø3,5 (h1 ≈ h2); masalah laptop hang & FAULT 8/24 |
| 11 Des | R6 final Ø3,5 T1 & T2; uji ketuk → GND sensor dirapikan; R7 selesai; **U_MAX 85** |
