# 06 · Keputusan Teknis & Riwayat

## Keputusan teknis

| # | Keputusan | Status & alasan |
|---|---|---|
| 1 | Konfigurasi coupled tank | ✅ Pompa → T1 (atas); variabel kendali = level T2 (bawah); tangki open-top |
| 2 | Sensor level | ✅ MPS20N0040D-S + HX710B, metode dip tube (⛔ ultrasonik; ⛔ MPX5010DP karena harga) |
| 3 | Letak eksekusi PID | ✅ 6 Nov: PID + safety guard di Arduino (Ts ±0,5 s, anti-windup); MATLAB = optimizer PSO + logger + fitness |
| 4 | Mikrokontroler | ✅ Arduino Uno R3 (⛔ ESP32) |
| 5 | Titik operasi tuning | ✅ 13 Nov: step T2 **10 → 15 cm** (⛔ 6 → 10, 6 Nov). Pengujian akhir 5/10/15/20 cm (12 Nov), tanpa pembanding |
| 6 | Sirkulasi | ✅ Reservoir bawah + pompa R385, sirkulasi tertutup |
| 7 | Rangka | ✅ 16 Nov: kerangka kayu balok 4×6 buatan sendiri (±Rp30.000) |
| 8 | Fitness function | ⚪ **Terbuka**: kombinasi berbobot ITAE, %OS, Ts, usaha kendali, dinormalisasi terhadap nilai acuan tetap (⛔ ZN). Bobot belum |
| 9 | Restriksi aliran outlet & kopling | ✅ 11 Des FINAL: cap orifice **Ø3,5 di T1 dan T2**, gangguan Ø1,8 |
| 10 | Lokasi final plant | ⚪ **Terbuka**: meja 80 cm (19 Nov) vs lantai (tempat R4 & tes diam lolos). Kalau lantai: ukur ulang tinggi angkat pompa + waterpass |
| 11 | Batas cutoff L/M | ✅ 8 Des: L (T2) 25 → **24**, M (T1) 24 → **23**, karena bibir bawah overflow 24,5 cm. Saat PID h1 harus < 23 cm |
| 12 | Cap Ø3,5 vs U_MAX vs setpoint tertinggi | ✅ 11 Des: opsi (a) naikkan U_MAX; setpoint 5/10/15/20 tetap; **U_MAX 85 %** (⛔ 75 → 90 → 85) |

### Detail #9 (cap orifice)
- Lubang penuh Ø25,3 mm → ±130 mL/s ≫ pompa 25,9 mL/s → wajib restriksi. Cap 3D print dipasang 10 Nov (T1 Ø4, T2 Ø3,5, gangguan Ø1,8).
- Pilihan cap T1 diserahkan pembimbing ke mahasiswa (20 Nov).
- Ø4,0 ⛔ gagal R6 8 Des (T1 kosong di setpoint rendah → plant praktis satu tangki). Ø3,8 ⛔ batal (h1 ±1,2 cm di SP 5). Ø3,2 (cap v2, 9 Des) ⛔ tidak dipakai.
- Ø3,5–Ø3,5 teruji 9 Des: h1 ≈ h2, tidak bocor → FINAL.
- Ditolak: cap T1 ≠ T2 (T1 kosong atau meluap), pasangan Ø4,0/Ø1,8, memperbesar lubang dengan paku panas (ukuran tidak bisa kembar).
- Kendala: mata bor ukuran kecil tidak ada di lab, akses printer 3D tidak ada lagi.
- Cadangan bila U_MAX kurang: ball valve outlet ditutup sebagian (posisi ditandai).

### Detail #12 (U_MAX)
- 8 Des: pompa lebih lemah dari model → h2 20 cm butuh ±74 % ≈ U_MAX 75 → ruang kendali hampir nol di SP 20.
- 11 Des pagi: U_MAX 90 (pompa linear sampai 100 %, R² 0,998).
- 11 Des sore (hasil R7): 72 % sudah cukup untuk h ≈ 20 cm; di 78 % h1 menyentuh 23 cm → FAULT 32. **U_MAX 85** tetap memberi ruang ±13 % di SP 20 dan mengurangi risiko cutoff saat PSO mencoba gain agresif. Pengaman tetap: M 23, L 24, watchdog 1,5 s.

## Keputusan/pertanyaan terbuka

| Topik | Catatan |
|---|---|
| Fitness (#8) | Bobot ITAE/%OS/Ts/usaha kendali dan nilai acuan normalisasi belum. Tentukan setelah R8 |
| Batas Kp, Ki, Kd | Dari karakterisasi pompa + model hasil identifikasi R8 |
| Parameter PSO w, c1, c2 | Belum. Batasan: parameter PSO tetap selama run |
| N, M, T_eval | Pilot N 5, M 5 → kunci dari `T_total = N × M × T_eval` |
| Lokasi plant (#10) | Meja vs lantai |
| Pembulatan duty di 15 % | Konfirmasi pembimbing |
| Lompatan meniskus saat PID (tanpa ketukan) | Cek di data R8/PID; bila perlu ujung dip tube "lonceng" Ø ±3 cm |
| Kalibrasi ulang T2 dengan teknik ketuk | Opsional, untuk menurunkan histeresis T2 ±0,27 cm |
| Info ke pembimbing | Batas baru L 24 / M 23, U_MAX 85, cap final Ø3,5 |

## Daftar yang ditolak / diganti (untuk BAB 3 "alternatif desain")

| Lama | Diganti | Alasan |
|---|---|---|
| MPX5010DP | MPS20N0040D-S + HX710B | Harga |
| ADS1115 | Tidak dipakai | HX710B sudah 24-bit |
| IRLZ44N + dioda | BTS7960 | Driver tersedia di LSKI, lebih aman |
| Tabung Ø80 | Kotak akrilik | — |
| Lubang penuh Ø25,3 | Cap orifice | ±130 mL/s ≫ 25,9 mL/s |
| Rangka aluminium/besi/tukang | Kayu buatan sendiri | Biaya |
| Baseline Ziegler–Nichols | Dihapus (10 Nov) | Keputusan: tanpa pembanding |
| Step 6 → 10 cm | 10 → 15 cm | Coupling nyata, tengah rentang |
| Penyangga 25/72 cm, ruang 34×26 | 18,5/61,1 cm, 27×17,4 | Ukuran aktual |
| `uji_kuras_logger.m`, `uji_noise_B3.m` | `logger_plant.m` | Format DATA v2 |
| Kalibrasi 12 Nov | R4 (3 & 7 Des) | Dip tube dipasang ulang |
| ESP32 | Uno R3 | — |
| Pompa submersible | R385 (submersible = cadangan) | — |
| Cap T1 Ø4,0 / Ø3,8 / Ø3,2 | Ø3,5 | R6 |
| U_MAX 75 → 90 | 85 | R7 |
| Cutoff L 25 / M 24 | L 24 / M 23 | Overflow 24,5 cm |
| Overflow "pusat 27 cm" | Bibir bawah 24,5 cm | Koreksi ukur 8 Des |
| AC 16 °C | AC 20 °C, menghadap dinding | Drift suhu selang sensor |
| Duty penahan 49/56/61/66 % (model) | 50/58/65/72 % (R6+R7) | Pompa lebih lemah dari model |
| Kapasitor 100 nF + pull-down EN (A1) | Tidak dipasang | R5 bersih |

## BOM & dana

- BOM Google Sheet (lihat 10). Per 20 Okt: 54 item, total **Rp1.808.200** (plafon sheet Rp1,2 juta, fleksibel). Kerangka kayu ±Rp30.000 (⛔ aluminium Rp370.000). Total terbaru belum dihitung ulang.
