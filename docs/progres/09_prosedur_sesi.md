# 09 · Prosedur Tetap Setiap Sesi

Berlaku sejak 11 Des 2026. Cetak atau buka saat di lab.

## A. Persiapan (± 50 menit sebelum rekam)

1. **Ruangan**: AC 20 °C, arah angin dikunci menghadap dinding (swing/otomatis mati). Nyalakan plant + AC **≥ 45 menit** sebelum tara.
2. **Laptop**: pakai charger, power mode **Best performance**, **USB selective suspend dimatikan**, **OneDrive di-pause**, Arduino langsung ke port USB laptop **tanpa hub**. Jangan sentuh laptop saat rekaman.
3. **Reservoir**: dengan kedua tangki kosong (sisa ±1,2 cm), isi sampai **GARIS ISI** (±1 cm di bawah ujung cap T2). Pastikan selang hisap tetap di dasar (pemberat).
4. **Kabel**: cek jumper D2–D5 rapat, sambungan 5V/GND sensor di breadboard rapat, kabel D4/D5 jauh dari selang overflow. Jangan tekan modul sensor.
5. **Valve**: atur sesuai uji (biasanya kopling T1→T2 dan outlet T2 buka penuh, gangguan tertutup). Selang buang pompa ke T1.

## B. Tara nol (wajib tiap sesi, sesaat sebelum pengambilan data)

6. Pastikan air di bawah ujung dip tube (tangki dikuras; T2 serap sisa air bila perlu), ketuk dip tube pelan.
7. Jalankan `tara_nol.m` **mode 1, tangki [1 2]**, isi level nol sesuai mistar, lalu **jawab `y`** (tanpa itu r0 tidak tersimpan).
8. Bila mengirim `K` manual lewat Serial Monitor, catat sendiri (tidak masuk `log_tara.csv`).

## C. Cek status firmware

9. Buka Serial Monitor (115200, Newline), ketik `?`. Harus terbaca:
   - `umax=85.0`
   - `hlim=24.00`
   - `hmax1=23.00`
   - watchdog `1500`
   - fault `0`
10. **Tutup Serial Monitor** sebelum menjalankan MATLAB. (Kalau port masih terkunci: di MATLAB `delete(serialportfind); clear all`.)

## D. Rekam

11. Atur `logger_plant.m` (MODE "log", `URUTAN` sesuai uji, nama file yang jelas). Jalankan.
12. Catat pembacaan mistar pada menit yang direncanakan (cross-check sensor).
13. Jangan sentuh kabel, meja plant, atau laptop selama rekam.
14. Saat level T1 mendekati 22 cm pada uji duty tinggi → siap STOP (cutoff M 23 akan memicu FAULT 32).

## E. Kalau muncul FAULT / error readline

15. Klik **STOP** di logger (**jangan tutup MATLAB**, supaya data tersimpan).
16. Catat kode fault (lihat tabel), simpan file, buka Serial Monitor dan ketik `?`, catat hasilnya.
17. Kirim `X` untuk reset fault setelah penyebab diperiksa.

| Kode | Arti | Tindakan |
|---|---|---|
| 1 | Watchdog (heartbeat MATLAB telat > 1,5 s) | Cek laptop (poin 2), USB |
| 2 / 4 | h1 / h2 ≥ L (24 cm) | Turunkan duty, cek overflow |
| 8 / 16 / 24 | Sensor 1 / 2 / keduanya error | Uji ketuk (pompa mati, `C 1`), rapikan jumper & 5V/GND sensor |
| 32 | h1 ≥ M (23 cm) | Duty terlalu tinggi untuk konfigurasi cap; turunkan |

## F. Selesai

18. Kembalikan `URUTAN = []` di logger.
19. Salin CSV + `_events.txt` + PNG dari `data_plant/` ke folder data repo / cadangan.
20. Matikan saklar 12 V pompa sebelum mencabut USB.

## Prosedur uji ketuk (diagnosis glitch)

Pompa mati, Serial Monitor `W 0` lalu `C 1` (streaming). Goyang pelan tiap kabel sensor satu per satu. Glitch di **kedua** sensor bersamaan → jalur bersama 5V/GND; glitch di satu sensor → jumper sensor itu. Setelah selesai `C 0`, `W 1500` (atau restart).

## Prosedur kalibrasi ulang (bila diperlukan)

Uji tahan isi 15 cm (turun < 0,1 cm/20 menit) → tes diam 10 menit (rentang < 0,2 cm) → `kalibrasi_sensor_V3_1.m` (titik naik + turun, ketuk dip tube 2–3× tiap titik, tunggu ±1 menit, baca bawah meniskus sejajar mata) → simpan `K` → verifikasi 3 titik (8/14/19 cm) dengan `verifikasi_T*.m` v3. Detail di [03](03_kalibrasi_sensor.md).
