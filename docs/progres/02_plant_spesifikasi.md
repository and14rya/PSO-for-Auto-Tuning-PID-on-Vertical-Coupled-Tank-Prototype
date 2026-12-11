# 02 · Spesifikasi Plant

Konfigurasi final per 11 Des 2026. Nilai yang diganti diberi ⛔ untuk riwayat.

## Ringkasan subsistem

| Subsistem | Komponen | Status |
|---|---|---|
| Tangki | Akrilik kotak ×2 (Surya Akrilik), open-top | ✅ Terpasang |
| Variabel kendali | Level Tank 2 (bawah), SISO | ✅ Dikunci |
| Sensor level | MPS20N0040D-S + HX710B (0–40 kPa, 24-bit), dip tube; 4 dibeli (2 pakai, 2 cadangan) | ✅ Terkalibrasi (R4) |
| Aktuator | Pompa diafragma 12 V R385 | ✅ Terkarakterisasi |
| Driver | BTS7960 / IBT-2 (HW-039), pinjam LSKI | ✅ |
| Mikrokontroler | Arduino Uno R3 | ✅ |
| Catu daya | Adaptor 12 V ≥ 3 A → saklar → B+/B− BTS7960 | ✅ |
| Restriksi aliran | Cap orifice 3D print di ujung nepel ball valve ½" | ✅ Final 11 Des |
| Rangka | Kerangka kayu balok 4×6, buatan sendiri | ✅ |
| Sirkulasi | Reservoir v3, sirkulasi tertutup | ✅ |

## Tangki

- Luar 10 × 10 × 30 cm, tebal 3 mm; **dalam 9,4 × 9,4 × 29,7 cm → A = 88,36 cm²**.
- Semua lubang Ø25,3 mm (⛔ Ø26,8) dengan bulkhead.
- **T1 (atas)**: outlet di dasar, pusat 2,5 cm dari tepi kiri → ball valve kopling → jatuh bebas ke T2.
- **T2 (bawah)**: outlet pusat 2,5 cm dari kiri → reservoir; **lubang gangguan** pusat 2,5 cm dari kanan → ball valve → reservoir.
- **Overflow** di dinding kanan menghadap belakang; **bibir bawah lubang overflow di 24,5 cm** mistar pada kedua tangki (koreksi 8 Des; ⛔ "pusat 27 cm"). Selang hijau 3/4" dari overflow T1 & T2 ke reservoir (terpasang 8 Des, R3 ✅).
- Dip tube di tengah belakang, ID ±6 mm, satu batang ±33 cm, tegak, ujung bawah di atas mur bulkhead.
  - Ujung dip tube T2 ±1,2 cm dari dasar (= tinggi sisa air tak terkuras). Ujung T1 ±1,6 cm (dari data R6 8 Des).
  - **Batas bawah ukur** sensor ≈ ujung dip tube (±1,3–1,6 cm); di bawahnya sensor membaca tekanan atmosfer. Aman karena setpoint terendah 5 cm.
- Selang sensor ID 2,5 / OD 4 mm: T1 81,3 cm, T2 62 cm. **Selang hanya masuk ±3 cm ke dip tube**, sambungan seal tape + lem tembak (lihat 03).
- Titik nol mistar = dasar dalam tangki (dikonfirmasi 21 Nov). Sisa air tak terkuras 1,2 cm di bawah bibir bulkhead.
- Rentang kerja T2 0–20 cm. Cutoff: **T2 24 cm (L)**, **T1 23 cm (M)** sejak 8 Des (⛔ 25/24).

## Restriksi aliran (cap orifice)

Lubang Ø25,3 mm terbuka penuh mengalirkan ±130 mL/s di h = 1 cm, padahal pompa maks 25,9 mL/s → wajib restriksi.

- Nepel kuningan ID 6,88 / OD 8,54 mm. Tinggi jatuh **L ≈ 8,65 cm** (bibir bulkhead → ujung nepel ±84,5 mm, sama di 3 lubang).
- Cap 3D print menyelubungi nepel (socket ID 8,75 mm, plate 2 mm). File: [`docs/cad/cap_orifice/`](../cad/cap_orifice/) (dibuat dengan `make_caps.py`, CadQuery).
- **Konfigurasi FINAL (11 Des)**: T1 outlet **Ø3,5** · T2 outlet **Ø3,5** · T2 gangguan **Ø1,8**.
  - ⛔ T1 Ø4,0 (gagal R6 8 Des: T1 praktis kosong) · ⛔ Ø3,8 (batal) · ⛔ cap v2 Ø3,2/Ø3,0 (socket ID 8,65; dibuat 8–9 Des, tidak dipakai karena mata bor & printer 3D tidak tersedia; arsip).
- Air dari cap **jatuh bebas** (tanpa selang) supaya L sama dengan saat uji kuras.
- Model outlet: `Q = Cd·a·√(2g(h + L)) = k·√(h + L)`, h = level di atas bibir bulkhead. Nilai k/Cd lihat [04](04_uji_dan_hasil.md).

## Kerangka

- Kayu balok 4×6 (±3,25 × 5,15 cm), dirakit sendiri 16 Nov, tanpa papan/silang, dipilox putih (⛔ aluminium 2020 Rp370.000 / besi siku / tukang Rp190.000; biaya kayu ±Rp30.000).
- Luar **33,5 × 27,7 × 92,75 cm**; ruang dalam antar tiang 27 × 17,4 cm.
- Penyangga 2 batang per tingkat (5,4 × 3,4 × 27,7 cm), membujur depan-belakang; jarak ke tiang kiri 4,6, antar penyangga 5,4, ke tiang kanan 6,3 cm.
- **Atas penyangga T2 = 18,5 cm, T1 = 61,1 cm** dari dasar kerangka (⛔ rencana 25/72).
- Tangki 9 cm dari belakang, 8 cm dari depan; 8 stopper 2 × 3 × 1,5 cm.
- Celah ujung cap T1 → bibir atas T2 = 5,3 cm.
- Catatan: file `UKURAN KERANGKA.xlsx` menyebut penyangga bawah "tank 1"; konvensi dokumen ini tetap T1 = atas.

## Reservoir & sirkulasi

- Wadah v3 30,6 × 23,6 × 12,6 cm, diputar dan diselipkan di bawah kerangka (menonjol depan-belakang).
- Ujung cap T2 ±1,5 cm di bawah bibir reservoir → muka air harus selalu di bawah ujung cap.
- Sirkulasi tertutup: pompa → T1 → T2 → reservoir; overflow T1 & T2 → reservoir.
- **11 Des**: debit pompa bergantung tinggi air reservoir (dua tangki di ±21 cm menampung ±3,5 L). Ujung **selang hisap diikat di dasar** dengan pemberat + kabel ties.
- **GARIS ISI reservoir** (spidol): saat tangki kosong (sisa ±1,2 cm), isi reservoir sampai ±1 cm di bawah ujung cap T2. **Wajib dicek tiap run.** Diverifikasi D 72 sampai h2 ≈ 20 cm: aman.
- Lokasi: plant & pompa di atas meja 80 cm (keputusan 19 Nov); kalibrasi R4 dilakukan dengan plant di **lantai**. ⚪ Lokasi final meja vs lantai belum diputuskan (keputusan #10).

## Pompa R385

- Diafragma 12 V, di meja samping reservoir.
- Karakterisasi 6 Nov (head 125 cm, 11,85 V): **deadzone 25 %** (24 % tidak mengalir), **Q maks 25,9 mL/s** (1,55 L/menit), fit `Q = 0,30·duty − 3,87` mL/s (R² 0,9982), histeresis 0,09 mL/s, laju naik level maks 0,29 cm/s.
- Head aktual (permukaan air reservoir → ujung selang buang di atas T1) ±77 cm (78 & 75,6 cm). Duty 50 % di meja ±10,9 mL/s.
- 8 Des: di plant aktual pompa **lebih lemah** dari model lama (66 % → h2 13,6 cm, bukan 20 cm). Kurva duty–level yang berlaku dari R6/R7 (lihat 04).
- Data: Google Sheet "Uji Debit Pompa R385" (lihat 10).

## Sensor level

- MPS20N0040D-S (0–40 kPa) + HX710B (ADC 24-bit), metode dip tube/kolom udara. 0–25 cm ≈ 0–2,45 kPa.
- Modul T1 di tiang kerangka, modul T2 di balok depan. **Jangan menekan modul** (kabel ties kencang di nepel → FAULT 16).
- HC-SR04 hanya untuk validasi silang (tidak dipakai di loop).
- Model: `raw = s·h + r0 → h = (raw − r0)/s`. Kalibrasi lihat [03](03_kalibrasi_sensor.md).

## Pin map Arduino Uno (✅ final; ⛔ D4–D7/EN D8 versi lama)

| Pin | Ke | Catatan |
|---|---|---|
| D2 / D3 | HX710B T1 OUT / SCK | |
| D4 / D5 | HX710B T2 OUT / SCK | Jauhkan kabel dari selang overflow |
| D7 | BTS7960 R_EN | HIGH di `setup()` |
| D8 | BTS7960 L_EN | HIGH di `setup()` |
| D9 | BTS7960 RPWM | PWM pompa 3,9 kHz |
| D10 | BTS7960 LPWM | Selalu LOW (satu arah) |
| 5V | VCC BTS7960 + VCC modul sensor | |
| GND | Lihat susunan GND di bawah | |

## Susunan ground & catu (dikonfirmasi 11 Des sore)

- Rail 12 V (pompa) terpisah dari 5 V logika; saklar di jalur 12 V.
- **GND BTS7960 dan GND sensor T1/T2 di baris breadboard terpisah, bertemu di pin GND Arduino** (titik temu tunggal). Susunan ini benar dan dipertahankan.
- **GND adaptor 12 V hanya ke B− BTS7960.**
- BTS7960 HW-039 sudah punya elco bawaan → kapasitor tambahan di input 12 V tidak mendesak.
- Sambungan 5V/GND sensor di breadboard **harus rapat**; sambungan longgar di jalur ini terbukti memicu glitch kedua sensor bersamaan (penyebab FAULT 8/24 tanggal 9 Des).
- Kapasitor 100 nF di modul sensor & pull-down 10 kΩ di EN (item A1) **tidak dipasang**: R5 bersih (0 glitch), firmware mematikan pompa saat boot.
- Jumper sensor D2–D5 peka sentuhan → kencangkan (lem tembak di pangkal konektor atau screw terminal shield). Jangan sentuh kabel/meja saat uji.
- Uji panas idle 1 jam: BTS7960, adaptor, Arduino tidak panas.

## File desain di repo

- `docs/hardware/SKEMATIK DAN KONFIGURASI.pdf`: skematik + tabel pin.
- `docs/hardware/UKURAN KERANGKA.xlsx`: ukuran kerangka aktual.
- `docs/cad/RAKIT AKTUAL WITH TANK full komponen.step`: rakitan 3D lengkap.
- `docs/cad/cap_orifice/`: cap Ø3,5 & Ø1,8 (STEP/STL), gambar potongan, `make_caps.py`.
- Belum di repo (ada di laptop): `kerangka_kayu_coupled_tank.step`, `vertical_coupled_tank_v3.step`, `SKEMATIK SIRKUIT.png`, file plate cap 13 pcs.
