# 05 · Firmware & Software

## Firmware Arduino `coupled_tank_fw`

| Versi | Tanggal | Isi | Status |
|---|---|---|---|
| v1 | 12 Nov | 2× HX710B (25 pulsa, 10 Hz), PWM 3,9 kHz di D9, serial 115200, perintah D/P/S/R/C/T/A/K/M/W/?, kalibrasi di EEPROM, cutoff T1 via M | Arsip (laptop: `coupled_tank_fw(FIRMWARE DIPAKE)/`) |
| v2 | 20 Nov | v1 + A5 (pemetaan duty, rate limiter) + safety guard C1–C4; PID belum | — |
| v2.1 | 20 Nov | Rentang raw sah diperlebar ke ±8,3 juta (offset modul sensor 1 ±5,2 juta) | **Versi ini yang ada di repo** (`firmware/coupled_tank_fw_v2/`) |
| v2.2 | 21 Nov | Filter lonjakan (> 200000 count ditolak, diterima lagi setelah 3 sampel konsisten) + interrupt off saat baca HX710B | Sempat FAULT 8 saat boot |
| **v2.3** | 21 Nov | v2.2 + **grace boot 3 s** untuk timeout sensor | ✅ **TERPASANG di Arduino sekarang** |

> ⚠️ **File sumber v2.2/v2.3 belum ada di repo** dan tidak ditemukan di folder `pengerjaan/FIRMWARE V2/` laptop (isinya masih v2.1). Cari di folder unduhan/sesi lain, lalu unggah ke `firmware/coupled_tank_fw_v2/` (timpa) supaya repo sama dengan yang terpasang. Selama belum ketemu, **jangan upload ulang v2.1** ke Arduino (akan kehilangan filter lonjakan & grace boot).

Panduan detail v2 (pemetaan duty, tabel perbedaan v1/v2, prosedur C1–C4): [`firmware/coupled_tank_fw_v2/PANDUAN_fw_v2.md`](../../firmware/coupled_tank_fw_v2/PANDUAN_fw_v2.md). Default di panduan itu (U_MAX 75, L 25, M 24) **sudah berubah**, lihat tabel parameter di bawah.

### Pemetaan duty (A5)

| Duty diminta | Duty dijalankan |
|---|---|
| < 15 % | 0 % (pompa mati) |
| 15 % – < 30 % | 30 % (DUTY_MIN; deadzone pompa 25 % + margin) |
| 30 % – U_MAX | sesuai permintaan |
| > U_MAX | U_MAX |

- Rate limiter 10 %/s di dalam [30, U_MAX]; start dari 0 langsung lompat ke 30 %; **berhenti selalu seketika**.
- ⚪ Aturan pembulatan di 15 % perlu dikonfirmasi pembimbing.

### Parameter yang berlaku sekarang (EEPROM, cek dengan `?`)

| Parameter | Perintah | Nilai sekarang | Disimpan EEPROM |
|---|---|---|---|
| Batas duty atas | `U` | **85** (umax=85.0) | Ya |
| Cutoff T2 | `L` | **24** (hlim=24.00) | Ya |
| Cutoff T1 | `M` | **23** (hmax1=23.00) | Ya |
| Watchdog | `W` | **1500 ms** (`W 0` mati sampai restart) | Tidak |
| Rate limiter | `G` | 10 %/s | Ya |
| Kalibrasi T1 | `K 1 s r0` | s 81289,330, r0 diperbarui tara | Ya |
| Kalibrasi T2 | `K 2 s r0` | s 89549,327, r0 diperbarui tara | Ya |
| Status fault | — | harus 0 sebelum mulai | — |

### Perintah serial (115200 baud, line ending Newline)

`D x` duty % · `P x` PWM 0–255 (ikut pemetaan) · `S` stop · `R` kirim 1 baris DATA · `C 1/0` streaming on/off · `T ms` periode DATA (default 100) · `A n` rata-rata n sampel → `AVG,n,mean1,std1,mean2,std2` · `K ch s r0` · `M h` · `L h` · `U x` · `G x` · `W ms` · `Z` ping/heartbeat · `X` reset fault · `?` status · `H` bantuan.

### Telemetri

`DATA,t_ms,raw1,raw2,h1,h2,duty_cmd,duty_act,status` (10 Hz).

**Kode status/fault** (bisa dijumlahkan): 0 normal · 1 watchdog · 2 h1 ≥ L · 4 h2 ≥ L · 8 sensor 1 error · 16 sensor 2 error · 32 h1 ≥ M. Contoh 24 = sensor 1 + sensor 2.

Deteksi sensor error: glitch, timeout 0,5 s, di luar rentang, nilai macet 3 s, debounce 5 sampel. Fault **terkunci** sampai `X` (atau port dibuka ulang → Arduino reset).

### Yang belum ada di firmware (🗓️ D2)

- **PID** Ts ±0,5 s, anti-windup (tempat disiapkan di fungsi `controlStep()`), perintah untuk menerima Kp/Ki/Kd/setpoint dari MATLAB.
- Diuji dulu melawan plant simulasi di MATLAB (processor-in-the-loop) sebelum ke plant fisik.

## Script MATLAB (R2025a)

| Script | Fungsi | Status |
|---|---|---|
| `kalibrasi_sensor_V3_1.m` | Kalibrasi titik naik + turun, koreksi drift nol, simpan via K | ✅ Aktif |
| `tara_nol.m` | Tara nol mode 1, tangki [1 2]: perbarui r0 di EEPROM, log ke `log_tara.csv`; **jawab y** | ✅ Aktif, wajib tiap sesi |
| `verifikasi_T1.m` v3 / `verifikasi_T2.m` v3 | Verifikasi 3 titik dengan tara (+ ketuk) | ✅ Aktif |
| `logger_plant.m` v2.2 | MODE "log" (URUTAN = [duty detik; …]) dan "noise" (R5), tombol Stop heartbeat (C1) | ✅ Aktif |
| `analisis_uji_kuras.m` v4 | Baca CSV logger_plant, buang glitch, median 21, fit grid L | Dipakai 13 Nov |
| `kalibrasi_sensor.m` (v1, 20 Nov) | Versi awal 10 titik | Di repo, diganti V3_1 |
| ⛔ `uji_kuras_logger.m`, `uji_noise_B3.m` | Format DATA v1 | Diganti `logger_plant.m` |
| Simulink `coupled_tank_pid.slx` + `build_coupled_tank.m` | Simulasi PID (tanpa PSO) model umum, Okt | Perlu update D1 |

> ⚠️ Di repo baru ada `matlab/kalibrasi_sensor.m` (versi lama) dan `matlab/logger_plant.m`. **Script aktif `kalibrasi_sensor_V3_1.m`, `tara_nol.m`, `verifikasi_T1.m`, `verifikasi_T2.m`, `logger_plant.m` v2.2, `analisis_uji_kuras.m` v4 belum diunggah** dan tidak ada di folder `pengerjaan/CODING MATLAB/` laptop (versi di sana bertanggal 20 Nov). Unggah ke `matlab/` begitu ditemukan.

### Cara pakai `logger_plant.m` (MODE "log")

- `URUTAN = [duty1 detik1; duty2 detik2; …]`, contoh R7: `[72 1200; 78 1200]`. `URUTAN = []` = hanya merekam (pompa tidak dikendalikan).
- **Setelah setiap uji, kembalikan `URUTAN = []`.**
- Hasil: `data_plant/<nama>_<tanggal>_<jam>.csv` + `_events.txt` + `.png`.
- 🗓️ Perbaikan opsional: simpan CSV per baris (tidak hilang bila crash) dan berhenti otomatis bila Arduino tidak mengirim data > 3 s.

## Aturan operasional COM port

- COM9 hanya bisa dipakai **satu program**. Tutup Serial Monitor / Arduino IDE sebelum menjalankan MATLAB.
- Sebelum memakai Serial Monitor atau upload firmware, jalankan di MATLAB: `delete(serialportfind); clear all`.
- Membuka port dari MATLAB me-reset Arduino (fault ikut ter-reset).
- Di Serial Monitor, pompa yang dijalankan manual (`D 50`) mati setelah 1,5 s karena watchdog → ketik `W 0` dulu untuk uji manual (kembali 1500 setelah restart).
