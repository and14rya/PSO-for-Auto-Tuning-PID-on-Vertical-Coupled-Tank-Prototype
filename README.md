# PSO for Auto-Tuning PID on Vertical Coupled-Tank Prototype

Repositori skripsi (Rancang Bangun) Teknik Elektro, Konsentrasi Teknik Kendali, Universitas Hasanuddin:

> **Implementasi Optimasi Parameter PID Menggunakan Particle Swarm Optimization untuk Pengendalian Level Air pada Vertical Coupled Tank**

Plant vertical coupled-tank (Arduino Uno R3, pompa R385 via BTS7960, sensor tekanan MPS20N0040D + HX710B) dihubungkan ke laptop yang menjalankan MATLAB. PSO di MATLAB menala Kp, Ki, Kd langsung pada plant fisik (hardware-in-the-loop) untuk mengendalikan level air Tank 2.

## 📘 Dokumentasi progres (mulai dari sini)

Progres lengkap per **11 Des 2026**: spesifikasi plant, kalibrasi, hasil uji (R1–R7, C1–C4), firmware & software, keputusan teknis, jadwal, prosedur tiap sesi, dan langkah berikutnya (R8 identifikasi plant).

➡️ **[docs/progres/README.md](docs/progres/README.md)**

Status singkat: plant selesai dan terkalibrasi · safety guard C1–C4 lolos (11/11) · cap orifice final Ø3,5 di T1 & T2 · U_MAX 85 % · berikutnya R8 identifikasi plant → PID di Arduino → kode PSO → ACC pembimbing → PSO di plant.

## Struktur folder

```
firmware/
  coupled_tank_fw_v2/        Sketch Arduino (folder harus bernama sama dengan .ino)
    coupled_tank_fw_v2.ino   Firmware v2.1: telemetri, pemetaan duty, safety guard C1–C4
    PANDUAN_fw_v2.md         Panduan firmware v2 (perintah serial, uji C1–C4)
matlab/
  kalibrasi_sensor.m         Kalibrasi sensor level (fit raw → cm, simpan ke EEPROM)
  logger_plant.m             Logger serial umum + mode uji noise
data/                        Data uji/log CSV (belum ada isinya)
docs/
  progres/                   Dokumentasi progres TA (10 bagian)
  draf/                      Draf BAB I–II dan paper Semhas
  hardware/                  Skematik, konfigurasi pin, ukuran kerangka
  cad/                       Model STEP rakitan plant
    cap_orifice/             Cap orifice Ø3,5 & Ø1,8 (STEP/STL) + make_caps.py
```

## Catatan

- Belum diunggah: firmware **v2.3** (versi yang terpasang di Arduino; v2.2 = filter lonjakan, v2.3 = grace boot), script aktif `kalibrasi_sensor_V3_1.m`, `tara_nol.m`, `verifikasi_T1.m`/`verifikasi_T2.m`, `logger_plant.m` v2.2, `analisis_uji_kuras.m` v4, dan CSV hasil uji. Lihat [docs/progres/05_firmware_software.md](docs/progres/05_firmware_software.md).
- `logger_plant.m` dan `kalibrasi_sensor.m` menyimpan hasil ke folder `data_plant/` relatif terhadap folder kerja MATLAB. Pindahkan CSV yang ingin disimpan ke `data/`.
- Sebelum menjalankan MATLAB, tutup Serial Monitor Arduino IDE (port COM hanya bisa dipakai satu program).
