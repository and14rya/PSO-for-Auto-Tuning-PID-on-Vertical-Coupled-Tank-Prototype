# 04 · Uji & Hasil

Urutan kronologis. Nama file CSV disebut supaya bisa dicari di folder `data_plant/` laptop.

## 1. Uji awal komponen

- **Uji bocor tangki 24 jam** tanpa elektronik: lolos.
- **Uji bocor valve** (13 Nov): isi 17 cm, semua valve tertutup, 10 menit: aman.
- **Uji panas idle 1 jam** (A2): BTS7960, adaptor, Arduino tidak panas.
- **Karakterisasi pompa** (6 Nov, head 125 cm): deadzone 25 %, Q maks 25,9 mL/s, `Q = 0,30·duty − 3,87` (R² 0,9982). Lihat [02](02_plant_spesifikasi.md).
- **Geometri outlet** (12 Nov): nepel ID 6,88 / OD 8,54 mm, L ≈ 8,65 cm; uji kuras T1 tanpa cap (910 mL dalam 25,6 s) → **Cd nepel 0,597**.

## 2. Uji kuras dengan sensor (12–13 Nov, valid)

Model `Q = k·√(h + L)`, L = 8,65 cm, h = level di atas bibir bulkhead. Air dari cap jatuh bebas, valve buka penuh. Analisis: `analisis_uji_kuras.m` (buang glitch, median 21 sampel, fit mulai 18 cm, fit L grid).

| Lubang | Cd | k (m^2,5/s) | Debit @ 5/10/15/20 cm (mL/s) |
|---|---|---|---|
| T1 outlet Ø4,0 (12 Nov) ⛔ cap tidak dipakai | 0,80 | 4,45e-5 | 15,8 @5 · 18,7 @10 · 23,4 @20 |
| **T2 outlet Ø3,5** | 0,71 | 3,04e-5 | 10,8 / 12,8 / 14,5 / 16,0 |
| **T2 gangguan Ø1,8** | 0,51 | 5,74e-6 | 2,1 / 2,4 / 2,7 / 3,0 |
| T2 outlet + gangguan | — | 3,60e-5 (= jumlah keduanya) | 12,9 / 15,2 / 17,2 / 19,0 |

- L hasil fit bebas 7,9–8,9 cm (cocok dengan ukuran fisik). RMSE fit T1 0,034 cm.
- **T1 dengan cap Ø3,5 belum diuji kuras tersendiri.** Dari R6 9 Des, h1 ≈ h2, jadi k T1 ≈ k T2. Untuk model awal R8 bisa dipakai k T1 ≈ 3,0–3,2e-5, lalu difit dari data R8. (Rasio k T1(Ø4,0)/T2(Ø3,5) yang terukur 8 Des = 1,37.)
- Uji pertama T1 (12 Nov 18:29) tidak valid: ±70 % sampel glitch karena jumper longgar. Uji T2 pertama tidak konsisten (L fit 1,0/3,6/26 cm) → diulang 13 Nov dengan tangki dipegang.
- Temuan saat itu: h2 meloncat ±0,5 cm di ±13,5 cm → belakangan terbukti karena selang sensor masuk sampai bawah dip tube (lihat 03).
- ⛔ Duty penahan dari model lama (49/56/61/66 % tanpa gangguan; 56/64/70/76 % dengan gangguan) **tidak berlaku** sejak R6.

## 3. Uji komunikasi & isi (20 Nov)

- fw v2 ↔ MATLAB (`logger_plant.m`): 7,3 menit, 4371 baris, periode 100 ms, jeda maks 101 ms, 0 glitch, 0 fault. **RTT belum diukur** (sisa A4).
- Isi air + cek bocor lolos. T1 20 cm dikuras → T2 naik 18,8 cm.
- Sekali FAULT 8 (timeout) saat pompa start/stop dan raw2 sesaat 2× lipat → fw v2.2 menambah filter lonjakan, v2.3 grace boot 3 s.

## 4. Checklist setelah rangka (R1–R8)

| Kode | Isi | Status |
|---|---|---|
| R1 | Konfirmasi ukuran kerangka, tinggi meja 80 cm, tinggi angkat pompa ±77 cm | ✅ 20 Nov |
| R2 | Stopper, tangki tegak (waterpass), mistar ditempel | ✅ 20 Nov |
| R3 | Selang & reservoir, termasuk selang overflow hijau 3/4" | ✅ 8 Des |
| R4 | Kalibrasi ulang penuh kedua sensor | ✅ T2 3 Des, T1 7 Des |
| R4a/R4b | Tes histeresis T2 / mitigasi drift suhu | ⏹️ Tidak diperlukan (7 Des) |
| R4c | Kalibrasi ulang T1 (perbaiki selang, uji tahan, kalibrasi, verifikasi) | ✅ 7 Des |
| R5 | Noise sensor saat pompa jalan, susunan final | ✅ 7 Des |
| R6 | Putuskan cap T1 | ✅ 11 Des: Ø3,5 di T1 & T2 |
| R7 | Uji level setimbang → batas duty atas | ✅ 11 Des sore: U_MAX 85 % |
| **R8** | **Identifikasi plant (step response dua tangki)** | ⏭️ **BERIKUTNYA** |

## 5. R5 — Noise saat pompa jalan (7 Des) ✅

`logger_plant.m` v2.2 MODE "noise", duty 0/30/60/90 % × 2 menit, tangki ±10 cm, valve tertutup, selang buang ke reservoir.

| Duty | std T1 (cm) | std T2 (cm) |
|---|---|---|
| 0 % | 0,003 | 0,001 |
| 30 % | 0,005 | 0,004 |
| 60 % | 0,006 | 0,003 |
| 90 % | 0,011 | 0,001 |

Peak-to-peak ≤ 0,036 cm, 0 glitch, 0 fault → kapasitor A1 tidak perlu, filter tambahan tidak wajib.

## 6. Safety guard C1–C4 (7–8 Des) ✅ 11/11 sub-uji lolos

| Uji | Hasil | File |
|---|---|---|
| C1a heartbeat dihentikan | Pompa mati 1,27 s, `FAULT,1` | `C1_20261207_165350.csv` |
| C1b USB dicabut | Pompa langsung mati | — |
| C2a DOUT sensor T1 (D2) dicabut | `FAULT,8`, pompa mati ±0,5 s | `c2a_20261207_171712.csv` |
| C2b DOUT sensor T2 (D4) dicabut | `FAULT,16`, pompa mati ±0,3–0,7 s | `C2_20261207_165931.csv` |
| C2c fault terkunci | `D 50` ditolak ("ERR fault aktif, kirim X untuk reset") sampai `X` | Serial Monitor (W 0 lalu W 1500) |
| C3a T2 ≥ L 24 | `FAULT,4` di h2 24,02 cm (mistar 24,2) | `C3a_20261208_162413.csv` |
| C3b T1 ≥ M 24 | `FAULT,32` di h1 24,01 cm | `c3b_20261208_155226.csv` |
| C3b ulang M 23 | `FAULT,32` di h1 23,08 cm (mistar akhir 23,5 vs sensor 23,20) | `C3b_ulang_20261208_163923.csv` |
| C4a D 100 | Naik 10 %/s, berhenti di U_MAX (saat itu 75 %) | — |
| C4b–d | D 10 → 0; D 20 → 30 %; D 0 → 0 | — |

- Percobaan C3a pertama (`C3a_20261208_161541`) dihentikan manual; tombol "Stop heartbeat" terklik → mati lewat watchdog = bukti tambahan C1.
- Cek akhir 60 s (`cek_akhir_20261207_173038.csv`): status 0, kedua sensor normal.
- Log lengkap: Google Sheet "uji C" dan tab "Log Uji C1-C4" (lihat 10). **Siap diajukan untuk ACC pembimbing**, sertakan info batas baru L 24 / M 23 dan U_MAX 85.

## 7. R6 — Pemilihan cap T1 (8–11 Des) ✅

| Run | Konfigurasi | Hasil |
|---|---|---|
| `R6cap40_20261208_175429.csv` (8 Des) | T1 Ø4,0, T2 Ø3,5, valve buka penuh | 50 % → h1 1,43 (di bawah dip tube, T1 praktis kosong) / h2 3,2 cm; 66 % → h1 3,2 / h2 13,6 cm; 0 fault → **⛔ Ø4,0 GAGAL** |
| Ø3,8 | — | ⛔ Batal: perkiraan h1 di SP 5 cm ±1,2 cm |
| `r6_35_20261209_130417` (9 Des) | T1 Ø3,5, T2 Ø3,5 | 55 % → h1 8,0 / h2 ≈ 8,0 cm; 65 % → h2 ±14,8 cm → **h1 ≈ h2, tidak bocor** |

Masalah 9 Des: FAULT 1 karena laptop hang 1,7–1,9 s (fix: charger, Best performance, USB selective suspend off, OneDrive pause, tanpa hub → jeda maks 0,17 s); run 121650 CSV hilang (readline timeout); FAULT 8/24 sensor timeout di t = 1336 s (penyebab ditemukan 11 Des: sambungan 5V/GND sensor longgar).

**Keputusan final 11 Des**: cap Ø3,5 di T1 dan T2. Lihat [06](06_keputusan_dan_riwayat.md) #9 dan #12.

## 8. R7 — Level setimbang & batas duty (11 Des sore) ✅

File `R7_20261211_165333` (cap Ø3,5 T1 & T2), URUTAN 72 % 1200 s lalu 78 % 1200 s, jeda PC maks 0,71 s.

- **72 %** → h1 steady ±20,2 cm, h2 → ±20 cm.
- **78 %** → h1 naik ke 23,0 cm → **FAULT 32 di detik 2102** (pengaman M bekerja).
- Uji ketuk sebelumnya (pompa mati, `C 1`): glitch di kedua sensor bersamaan saat kabel digoyang → sambungan 5V/GND sensor breadboard longgar → dirapikan → R7 ±35 menit 0 glitch, 0 sensor fault.

**Kurva duty–level (gabungan R6 55 % → 8,0 cm dan R7 72 % → 20,2 cm), berlaku sekarang:**

| Setpoint T2 | Duty penahan |
|---|---|
| 5 cm | ±50 % |
| 10 cm | ±58 % |
| 15 cm | ±65 % |
| 20 cm | ±72 % |
| 10 cm + valve gangguan Ø1,8 | ±73 % |

⛔ Perkiraan 9 Des (48–50 / 66–69 / 72–77 %) dan 8 Des (53/74 %) diganti tabel ini. Angka ini interpolasi dua titik; R8 akan memberi titik tambahan.

**U_MAX final 85 %** (⛔ 75 → 90 → 85): ruang kendali ±13 % di SP 20 cm, mengurangi risiko h1 > 23 cm (cutoff) saat PSO mencoba gain agresif. U tersimpan di EEPROM (dicek cabut-colok USB) → logger tidak perlu mengirim `U`.

Catatan: h2 open-loop butuh **> 20 menit** untuk steady → segmen R8 minimal 25–30 menit, dan T_eval PSO perlu dicek ulang.

## 9. Temuan masalah & solusinya (ringkas)

| Masalah | Penyebab | Solusi |
|---|---|---|
| Loncatan h2 ±0,5 cm, kalibrasi T2 gagal 24 Nov | Selang sensor masuk sampai bawah dip tube | Selang masuk ±3 cm + kedap udara |
| Drift nol ±0,4–0,5 cm / 30 menit | Suhu udara di selang (AC) | AC 20 °C menghadap dinding, plant+AC ≥ 45 menit, tara tiap sesi |
| Glitch raw (−1, 0, 4194303, 8388607) | Jumper longgar / kabel dekat selang overflow | Rapatkan, jauhkan D4/D5 dari selang, lem tembak |
| FAULT 8/24 saat pompa jalan (9 Des) | Sambungan 5V/GND sensor breadboard longgar | Dirapikan; uji ketuk bila muncul lagi |
| FAULT 1 saat run panjang | Laptop hang 1,7–1,9 s → heartbeat telat | Prosedur laptop (charger, Best performance, dll.) |
| CSV hilang saat readline timeout | Logger menyimpan di akhir | Opsional: simpan CSV per baris + stop bila diam > 3 s |
| Debit pompa turun saat reservoir surut | Selang hisap hampir menyedot udara | Pemberat selang hisap + garis isi reservoir |
| FAULT 16 saat menekan modul | Kabel ties kencang di nepel modul | Jangan tekan modul |
