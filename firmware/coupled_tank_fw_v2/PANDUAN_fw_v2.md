# Firmware coupled_tank_fw v2 — Panduan

Plant Vertical Coupled-Tank (Skripsi PSO-PID) · Arduino Uno R3 · 20 Nov 2026

Isi v2 = v1 + **A5** (pemetaan duty + rate limiter) + **safety guard C1–C4**. PID belum ada (menyusul di D2). Tempatnya sudah disiapkan di fungsi `controlStep()`. Pin **tidak berubah**.

Firmware sudah lolos compile untuk Uno (flash 16,2 KB = 49,6%, RAM 424 B = 20,7%). Logika safety juga lolos uji simulasi di laptop (22/22 kasus): watchdog trip dalam 1,51 s, sensor timeout dalam 0,5 s, glitch tunggal tidak memicu fault. **Uji di plant asli (C1–C4) tetap wajib.**

---

## 1. Aturan pemetaan duty (A5)

| Duty yang diminta | Duty yang dijalankan |
|---|---|
| < 15 % (termasuk 0) | **0 %** (pompa mati) |
| 15 % sampai < 30 % | **30 %** |
| 30 % sampai U_MAX | sama dengan yang diminta |
| > U_MAX | **U_MAX** (default 75 %) |

**Alasan:**
- Deadzone pompa ada di 25%. Di bawah itu motor hanya berdengung dan memanas tanpa mengalirkan air. 30% adalah duty terendah yang pasti mengalir (deadzone + margin 5%).
- Batas 15% adalah titik tengah antara 0 dan 30%. Dengan begitu, rata-rata selisih antara duty yang diminta dan yang dijalankan paling kecil, dan perlakuannya simetris.
- Perintah yang sangat kecil (misalnya keluaran PID yang hampir nol) membuat pompa mati, bukan terus-menerus menyala di 30%.

## 2. Rate limiter

- Di dalam rentang [30, U_MAX], duty aktual berubah paling cepat **10 %/detik** (bisa diubah dengan `G`).
- Saat start dari 0, duty **langsung lompat ke 30%** supaya tidak berlama-lama di deadzone, lalu naik bertahap.
- **Berhenti selalu seketika** (lewat `S`, saat fault, atau saat duty yang diminta < 15%). Untuk keselamatan, berhenti tidak boleh ditunda oleh rate limiter.

## 3. Tabel perbedaan v1 dan v2

| Fitur | v1 (lama) | v2 (baru) | Alasan |
|---|---|---|---|
| Duty pompa | Semua nilai 0–100% langsung dijalankan | Dipetakan ke {0} ∪ [30, U_MAX] | Tidak jalan di deadzone, tidak melebihi batas atas |
| Batas duty atas | Tidak ada | `U` (default 75%, disimpan di EEPROM) | Batas final diputuskan di R7 |
| Perubahan duty | Langsung loncat | Maks 10 %/s (`G`) | Pompa tidak tersentak, mekanik lebih awet |
| Watchdog serial | Opsional (`W`), default mati | **Aktif default 1,5 s**. Pompa mati kalau tidak ada perintah serial | C1: kalau MATLAB macet, pompa tidak terus mengisi tangki |
| Cutoff level | Hanya Tank 1 (`M`, default 24 cm) | **Kedua tangki ≥ 25 cm** (`L`), dan `M` untuk Tank 1 tetap ada | C3 |
| Sensor error | Tidak dicek | Glitch (−1, 0, 4194303, nilai jenuh), raw di luar 1–6 juta, level di luar −3 sampai 35 cm, HX710B diam > 0,5 s, atau nilai macet 3 s → pompa mati | C2 |
| Glitch tunggal | Ikut terbaca sebagai level | Diabaikan; level memakai nilai valid terakhir. Fault baru terjadi kalau **5 sampel buruk berturut-turut** (0,5 s) | Satu glitch tidak langsung mematikan pompa |
| Setelah fault | Pompa mati, lalu bisa langsung dinyalakan lagi | **Fault terkunci**: perintah `D`/`P` ditolak sampai dikirim `X` | Operator harus sadar dan memeriksa penyebabnya |
| Format DATA | `DATA,t_ms,raw1,raw2,h1,h2,pwm,duty` (7 angka) | `DATA,t_ms,raw1,raw2,h1,h2,duty_cmd,duty_act,status` (8 angka) | Duty perintah vs aktual dan kode fault ikut tercatat |
| `raw` di DATA | Raw terakhir | Raw terakhir yang diterima (glitch tetap terlihat). Level dihitung dari raw valid terakhir | Glitch masih bisa dihitung di MATLAB |
| Perintah `P` | PWM langsung ke pompa | Diubah ke duty, lalu ikut pemetaan dan rate limiter | Tidak bisa melewati safety |
| Perintah `A` | Menunggu selamanya kalau sensor mati | Timeout, keluar `ERR A timeout` | Script tidak hang |
| Perintah baru | — | `U`, `G`, `L`, `Z` (ping), `X` (reset fault) | — |
| EEPROM | Kalibrasi di alamat 0 | Kalibrasi **tetap di alamat 0** (nilai lama tetap terbaca); parameter v2 di alamat 64 | Upload v2 tidak menghapus kalibrasi |

**Yang berubah dan perlu diperhatikan:**
1. Format DATA bertambah satu kolom. Script lama (`uji_kuras_logger.m`, `uji_noise_B3.m`) **tidak membaca data v2**. Pakai `logger_plant.m`. Untuk uji kuras, pakai `logger_plant.m` dengan `MODE = "log"` dan `URUTAN = []`.
2. Di Serial Monitor, kalau pompa dijalankan manual (misalnya `D 50`), pompa akan mati setelah 1,5 s karena watchdog. Untuk uji manual, ketik `W 0` dulu. Nilai ini kembali ke 1500 setelah Arduino restart.

## 4. Daftar perintah serial v2

Serial 115200 baud, line ending "Newline".

| Perintah | Fungsi | Disimpan di EEPROM? |
|---|---|---|
| `D x` | Duty x % (dipetakan, lihat bagian 1) | — |
| `P x` | PWM 0–255 (diubah ke duty, ikut pemetaan) | — |
| `S` | Stop pompa seketika | — |
| `R` | Kirim 1 baris DATA | — |
| `C 1` / `C 0` | Streaming DATA nyala / mati | — |
| `T ms` | Periode DATA 100–5000 ms (default 100 = 10 Hz) | — |
| `A n` | Rata-rata n sampel tiap sensor → `AVG,n,mean1,std1,mean2,std2` | — |
| `K ch s r0` | Simpan kalibrasi sensor ch (1/2) | Ya |
| `M h` | Batas Tank 1 (cm), 0 = mati | Ya |
| `L h` | Batas darurat kedua tangki (cm), default 25 | Ya |
| `U x` | Batas duty atas U_MAX 30–100 %, default 75 | Ya |
| `G x` | Rate limiter %/s, default 10 | Ya |
| `W ms` | Watchdog, default 1500; `W 0` = mati sampai restart | Tidak |
| `Z` | Ping/heartbeat (tanpa balasan) | — |
| `X` | Reset fault (duty kembali 0) | — |
| `?` | Status lengkap + kalibrasi | — |
| `H` | Bantuan | — |

**Kode status/fault** (kolom terakhir DATA, bisa dijumlahkan): 0 normal · 1 watchdog · 2 h1 ≥ L · 4 h2 ≥ L · 8 sensor 1 error · 16 sensor 2 error · 32 h1 ≥ M.

## 5. Prosedur uji safety guard C1–C4 (untuk ACC pembimbing)

**Persiapan:**
- **Ujung selang hisap dan selang buang pompa dicelupkan ke ember**, jadi air hanya berputar di ember. Sensor tetap di tangki.
- Isi kedua tangki ±10 cm.
- Upload v2, lalu buka `logger_plant.m`, set `MODE = "log"`, dan isi `URUTAN` sesuai uji. Satu file log untuk tiap uji.
- Catat hasilnya di sheet **"Log Uji C1-C4"** pada `tabel_kalibrasi_sensor.xlsx`.

| Uji | Langkah | Kriteria lolos |
|---|---|---|
| **C1a** | `URUTAN = [50 120]`. Setelah duty stabil, tekan tombol **"Stop heartbeat (uji C1)"** | Pompa mati **≤ 2 s**, muncul `FAULT,1`. Script mencetak "pompa mati x s setelah heartbeat dihentikan" |
| **C1b** | Duty 50 %, cabut kabel USB | Pompa langsung mati (Arduino dan driver kehilangan catu 5 V) |
| **C2a** | `URUTAN = [50 120]`, cabut kabel **OUT** sensor Tank 1 | Pompa mati **≤ 1 s**, `FAULT,8` |
| **C2b** | Sama, untuk sensor Tank 2 | Pompa mati ≤ 1 s, `FAULT,16` |
| **C2c** | Pasang lagi kabel sensor **tanpa** mengirim X, coba `D 50` dari Serial Monitor | Ditolak: `ERR fault aktif` (fault terkunci) |
| **C3a** | `URUTAN = [40 600]`, tuang air ke Tank 2 pelan-pelan sampai > 25 cm | Pompa mati saat h2 ≥ 25 cm, `FAULT,4` |
| **C3b** | Sama, untuk Tank 1 | Pompa mati saat h1 ≥ 24 cm (`M 24`), `FAULT,32` |
| **C4a** | `URUTAN = [100 15]` | `duty_act` naik bertahap ≤ 10 %/s dan berhenti di **75 %** |
| **C4b** | `URUTAN = [10 10]` | `duty_act` = **0** |
| **C4c** | `URUTAN = [20 10]` | `duty_act` = **30 %** |
| **C4d** | `URUTAN = [30 10; 70 10]` | Naik 30 → 70 % butuh ±4 s |

**Catatan:**
- Overflow Tank 2 mulai sekitar 25,4 cm, jadi di C3 tuang air pelan-pelan. Air overflow mengalir ke reservoir.
- Di setiap CSV, kolom `duty_cmd`, `duty_act`, dan `status` adalah bukti untuk pembimbing. File `_events.txt` mencatat jam setiap kejadian.
- Setelah setiap uji yang memicu fault, kirim `X` (atau jalankan ulang script; membuka port me-reset Arduino).

## 6. Urutan kerja besok

1. Upload `coupled_tank_fw_v2.ino`. Di Serial Monitor ketik `?` dan pastikan muncul `STATUS,fw=2,...umax=75.0,rate=10.0,hlim=25.00,...`. **Tutup Serial Monitor**.
2. **R4:** jalankan `kalibrasi_sensor.m` untuk Tank 1, lalu Tank 2 (ada titik rapat 12,5/13,5/14,5). Simpan K, lalu verifikasi 3 titik. Isi juga `tabel_kalibrasi_sensor.xlsx` sebagai catatan.
3. **R5:** pindahkan sementara selang buang pompa ke reservoir. Jalankan `logger_plant.m` dengan `MODE = "noise"` (±8,5 menit). U_MAX otomatis dinaikkan ke 90% selama uji, lalu dikembalikan.
4. Kalau sempat: uji C1–C4.
