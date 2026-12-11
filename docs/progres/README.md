# Dokumentasi Progres Tugas Akhir

**Implementasi Optimasi Parameter PID Menggunakan Particle Swarm Optimization untuk Pengendalian Level Air pada Vertical Coupled Tank**

Andi Muhammad Arya Syafiqih · S1 Teknik Elektro, Konsentrasi Teknik Kendali · Laboratorium Sistem Kendali dan Instrumentasi (LSKI), Universitas Hasanuddin

Status per **11 Desember 2026 (sore)**. Dokumen ini dibuat supaya pekerjaan bisa dilanjutkan tanpa bantuan asisten AI: semua angka, keputusan, prosedur, dan to-do yang berlaku ada di sini.

---

## Ringkasan posisi sekarang (11 Des 2026)

- **Tahap 3 (Pembuatan alat & pengambilan data) berjalan.** Tahap 1 (judul, ACC 22 Sep) dan Tahap 2 (15 referensi, ACC 13 Okt) selesai.
- **Plant fisik selesai dirakit dan berfungsi**: dua tangki akrilik vertikal, pompa R385 + BTS7960, sensor tekanan MPS20N0040D-S + HX710B (metode dip tube), Arduino Uno R3, firmware **v2.3** dengan safety guard.
- **Kalibrasi sensor R4 sah untuk kedua tangki** (T2 3 Des, T1 7 Des). Tara nol wajib tiap sesi.
- **Safety guard C1–C4 lolos semua (11/11 sub-uji, 8 Des)** → log siap diajukan untuk ACC pembimbing.
- **R6 selesai (11 Des)**: cap orifice **Ø3,5 mm di outlet T1 dan T2** (final), gangguan Ø1,8 mm.
- **R7 selesai (11 Des sore)**: **U_MAX final 85 %**. Duty untuk menahan level T2: 5 cm ±50 %, 10 cm ±58 %, 15 cm ±65 %, 20 cm ±72 %; dengan valve gangguan terbuka di 10 cm ±73 %.
- **Berikutnya: R8 identifikasi plant** (step response open-loop, tiap segmen ≥ 25–30 menit karena h2 butuh > 20 menit untuk steady).
- PID belum diimplementasikan di firmware; kode PSO belum ditulis untuk plant riil (baru simulasi awal di Simulink dengan model umum).

## Isi dokumentasi

| File | Isi |
|---|---|
| [01_identitas_dan_arsitektur.md](01_identitas_dan_arsitektur.md) | Judul, ruang lingkup, batasan, arsitektur HIL, pembagian tugas Arduino vs MATLAB |
| [02_plant_spesifikasi.md](02_plant_spesifikasi.md) | Tangki, cap orifice, kerangka, reservoir, pompa, sensor, driver, pin map, wiring GND |
| [03_kalibrasi_sensor.md](03_kalibrasi_sensor.md) | Kalibrasi yang berlaku (EEPROM), metodologi, riwayat kalibrasi gagal & penyebabnya |
| [04_uji_dan_hasil.md](04_uji_dan_hasil.md) | Uji kuras, uji pompa, R1–R7, noise R5, safety guard C1–C4, temuan masalah |
| [05_firmware_software.md](05_firmware_software.md) | Versi firmware, perintah serial, kode fault, script MATLAB, aturan COM port |
| [06_keputusan_dan_riwayat.md](06_keputusan_dan_riwayat.md) | Keputusan teknis #1–#12, keputusan terbuka, daftar yang ditolak/diganti |
| [07_jadwal_dan_tracker.md](07_jadwal_dan_tracker.md) | Roadmap 5 tahap, jadwal mingguan Tahap 3, status tracker |
| [08_langkah_berikutnya.md](08_langkah_berikutnya.md) | To-do berurutan: R8, D1–D3, ACC, pilot PSO, PSO penuh, pengujian akhir |
| [09_prosedur_sesi.md](09_prosedur_sesi.md) | Prosedur tetap setiap sesi (checklist), prosedur sensor, penanganan FAULT |
| [10_referensi_dan_sumber.md](10_referensi_dan_sumber.md) | 15 referensi ACC (DOI), lokasi Notion / Google Sheets / folder lokal |

Dokumen terkait di repo:
- [`firmware/coupled_tank_fw_v2/PANDUAN_fw_v2.md`](../../firmware/coupled_tank_fw_v2/PANDUAN_fw_v2.md): panduan firmware v2 (pemetaan duty, rate limiter, perintah serial, prosedur C1–C4). Ditulis 20 Nov, jadi beberapa default di sana sudah berubah (lihat 05).
- [`docs/cad/cap_orifice/`](../cad/cap_orifice/): file cap orifice Ø3,5 dan Ø1,8 (STEP/STL) + script generator.
- `docs/hardware/`, `docs/draf/`, `docs/cad/`: skematik, ukuran kerangka, draf BAB I–II, paper Semhas mentah, STEP rakitan.

## Aturan kerja penting (jangan dilanggar)

1. **PSO tidak dibandingkan dengan metode apa pun** (termasuk Ziegler–Nichols) di draft, paper, fitness, maupun pengujian (keputusan tegas 10 Nov 2026).
2. **PSO otomatis tanpa pengawasan baru boleh jalan setelah ACC pembimbing** atas log safety guard C1–C4.
3. **BAB 4–5 skripsi tidak ditulis sebelum data riil ada.**
4. Rantai dependensi tidak boleh dibalik: perakitan & kalibrasi → uji serial → identifikasi → safety guard → ACC → PSO → pengujian akhir.
5. Setiap sesi ikuti [prosedur tetap](09_prosedur_sesi.md) (tara nol, cek `?`, garis isi reservoir, laptop mode Best performance).

## Konvensi

- **T1 = Tank 1 (atas)**, **T2 = Tank 2 (bawah, variabel yang dikendalikan)**.
- Level `h` dalam cm dari **dasar dalam tangki** (titik nol mistar).
- Tanda: ✅ fakta/selesai · 🗓️ rencana · ⚪ belum diputuskan · ⛔ diganti/batal (disimpan sebagai riwayat).
- Semua tanggal tahun 2026 kecuali disebut 2027.
