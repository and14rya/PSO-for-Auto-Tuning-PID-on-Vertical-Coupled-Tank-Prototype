# 08 · Langkah Berikutnya

Urutan wajib: **R8 → D1 → D2 → D3 → ACC pembimbing → pilot PSO → PSO penuh → pengujian akhir → analisis**. To-do kecil yang menyertai ada di bagian akhir.

## 0. Sebelum mulai (sekali saja)

- [ ] Cari dan unggah file yang belum ada di repo: firmware **v2.3** (terpasang di Arduino), `kalibrasi_sensor_V3_1.m`, `tara_nol.m`, `verifikasi_T1.m`, `verifikasi_T2.m`, `logger_plant.m` v2.2, `analisis_uji_kuras.m` v4, serta CSV penting (R4, C1–C4, R5, R6, R7) ke `data/`.
- [ ] Ajukan log C1–C4 ke pembimbing (bisa sekarang). Informasikan: cap final Ø3,5 T1 & T2, U_MAX 85 %, cutoff L 24 / M 23, setpoint 5/10/15/20 tetap.
- [ ] Putuskan lokasi final plant (meja 80 cm vs lantai). Kalibrasi berlaku untuk lantai. Kalau pindah ke meja: ukur ulang tinggi angkat pompa, cek waterpass, tes diam, dan pertimbangkan verifikasi ulang 3 titik.

## 1. R8 · Identifikasi plant (BERIKUTNYA)

Tujuan: model dinamika dua tangki dari data riil → Ts kendali, T_eval PSO, batas Kp/Ki/Kd, dan model Simulink untuk dry-run.

Kondisi: cap Ø3,5 T1 & T2, valve kopling & outlet T2 buka penuh, valve gangguan tertutup, selang pompa ke T1, reservoir di garis isi, tara dulu, ikuti [prosedur sesi](09_prosedur_sesi.md).

**Usulan desain uji** (tiap segmen ≥ 25–30 menit karena h2 butuh > 20 menit untuk steady). Ini usulan awal, belum diputuskan:

| Run | URUTAN (`logger_plant.m`) | Tujuan |
|---|---|---|
| R8a | `[58 1800; 65 1800; 58 1800]` | Step naik & turun di sekitar titik tuning (h2 ±10 → ±15 → ±10 cm) → K, τ1, τ2, θ |
| R8b | `[50 1800; 58 1800; 50 1800]` | Titik rendah (5 → 10 cm) → cek non-linearitas |
| R8c | `[65 1800; 72 1800; 65 1800]` | Titik tinggi (15 → 20 cm); STOP bila h1 mendekati 22 cm |
| R8d (opsional) | Di 58 % steady, buka valve gangguan 20–30 menit, lalu tutup | Respons terhadap gangguan, k gangguan dengan cap final |

Catatan:
- Mulai dari kondisi steady (awali dengan segmen duty awal ±30 menit, atau isi tangki manual dekat level awal).
- Catat pembacaan mistar di akhir tiap segmen untuk cross-check sensor.
- Kembalikan `URUTAN = []` setelah selesai.

**Analisis yang diharapkan:**
1. Fit model **FOPDT** (K, τ, θ) dari duty → h2 di tiap titik operasi; bandingkan gain/τ antar titik (non-linear ∝ √h). Ini bahan diskusi robustness di BAB 4.
2. Fit model **fisik dua tangki** nonlinear:
   `A·dh1/dt = Qp(u) − k1·√(h1' + L)` dan `A·dh2/dt = k1·√(h1' + L) − k2·√(h2' + L)`,
   dengan A = 88,36 cm², L = 8,65 cm, h' = level di atas bibir bulkhead (level mistar dikurangi ±1,0–1,2 cm), `Qp(u)` linear di atas deadzone. Fit `Qp` dan k1 (nilai awal k2 = 3,04e-5 m^2,5/s).
3. Tentukan **Ts kendali** (rencana ±0,5 s; justifikasi dari τ dan θ, misal Ts ≤ τ/10) dan **T_eval** per partikel (waktu settling step 10 → 15 cm + margin).
4. Hitung ulang estimasi `T_total = N × M × T_eval`.

## 2. D1 · Update model Simulink

- Masukkan A 88,36 cm², kurva pompa dari R8, k/Cd cap Ø3,5 (T1 & T2) dan Ø1,8, L 8,65 cm, sisa air 1,2 cm, deadzone & pemetaan duty firmware ({0} ∪ [30, 85] %, rate 10 %/s), noise sensor ±0,01 cm.
- Validasi: respons model mengikuti data R8.

## 3. D2 · PID di Arduino (processor-in-the-loop)

- Tambahkan PID di `controlStep()` firmware: Ts tetap (±0,5 s), **anti-windup** (clamping/back-calculation terhadap {0} ∪ [30, U_MAX]), derivative on measurement + filter.
- Perintah serial baru untuk Kp, Ki, Kd, setpoint, start/stop mode PID.
- Pengaman tetap aktif (watchdog, L/M, sensor error, fault terkunci).
- Uji melawan plant simulasi di MATLAB lewat serial sebelum ke plant fisik.

## 4. D3 · Kode PSO + fitness + logger + checkpoint

- Fitness (#8, masih terbuka): kombinasi berbobot **ITAE, %OS, Ts, usaha kendali**, dinormalisasi terhadap **nilai acuan tetap** (bukan ZN, tanpa pembanding). Tentukan bobot dan acuan setelah R8.
- Batas pencarian Kp, Ki, Kd dari model R8 (dan duty penahan 58–65 %).
- Satu evaluasi partikel: set gain → kembalikan ke h2 = 10 cm dan tunggu steady → step ke 15 cm → rekam selama T_eval → hitung fitness.
- **Wajib cek kolom `status`**: ≠ 0 → evaluasi gagal, beri penalti, stop/kirim `X` sesuai prosedur.
- Checkpoint tiap iterasi (posisi, kecepatan, pbest, gbest ke .mat) supaya bisa dilanjutkan bila run terputus.
- Dry-run ke model Simulink lewat protokol serial yang sama → satu siklus end-to-end tanpa error.

## 5. 🔒 ACC pembimbing

PSO otomatis tanpa pengawasan **tidak boleh** jalan sebelum pembimbing menyetujui log safety guard.

## 6. Pilot PSO → PSO penuh

- Pilot **N 5, M 5** → ukur T_eval aktual → kunci N dan M.
- PSO penuh: **minimal 3 run independen**, checkpoint, grafik konvergensi + gain terbaik tiap run, laporkan best/mean/std. Nyatakan jujur bahwa jumlah run dibatasi waktu HIL.
- Parameter PSO (w, c1, c2) tetap selama run.

## 7. Pengujian akhir & analisis

- Setpoint T2 **5, 10, 15, 20 cm**, step naik dan turun, tracking.
- Disturbance rejection: valve gangguan Ø1,8 di **SP 10 cm** (D1–D3).
- Metrik: Tr, Ts, %OS, ess, IAE, ITAE; min. 3 pengulangan per skenario; **tanpa pembanding metode lain**.
- Bahas non-linearitas (gain plant berubah terhadap √h) sebagai uji robustness lintas level.

## 8. Penulisan

- Lanjutkan draft paper Semhas (IEEE A4, ID + EN) dan BAB I–III. **BAB 4–5 baru setelah data riil.**
- Masukkan ke metodologi: kondisi ruangan AC 20 °C, prosedur tara, teknik ketuk, selang ±3 cm, uji tahan, batas ukur dip tube, ketidakpastian ±0,2–0,3 cm.

## To-do kecil (menyertai)

- [ ] (Opsional) `logger_plant.m`: simpan CSV per baris + berhenti sendiri bila Arduino diam > 3 s.
- [ ] Uji gangguan D1–D3 di SP 10 cm (butuh ±73 % duty).
- [ ] Ukur RTT serial (sisa A4).
- [ ] Kembalikan `URUTAN = []` setelah setiap uji.
- [ ] Uji ketuk (pompa mati, `C 1`) bila glitch/sensor timeout muncul lagi.
- [ ] Bila mengganggu saat PID: ujung dip tube "lonceng" Ø ±3 cm (lompatan meniskus).
- [ ] Opsional: kalibrasi ulang T2 dengan teknik ketuk.
- [ ] Hitung ulang total BOM.
