# PSO for Auto-Tuning PID on Vertical Coupled-Tank Prototype

Repositori skripsi (Rancang Bangun) Teknik Elektro, Konsentrasi Teknik Kendali, Universitas Hasanuddin:

> **Implementasi Optimasi Parameter PID Menggunakan Particle Swarm Optimization untuk Pengendalian Level Air pada Vertical Coupled Tank**

Plant vertical coupled-tank (Arduino Uno R3, pompa R385 via BTS7960, sensor tekanan MPS20N0040D + HX710B) dihubungkan ke laptop yang menjalankan MATLAB. PSO di MATLAB menala Kp, Ki, Kd langsung pada plant fisik (hardware-in-the-loop) untuk mengendalikan level air Tank 2.

## Struktur folder

```
firmware/
  coupled_tank_fw_v2/        Sketch Arduino (folder harus bernama sama dengan .ino)
    coupled_tank_fw_v2.ino   Firmware v2.1: telemetri, pemetaan duty, safety guard C1–C4
matlab/
  kalibrasi_sensor.m         Kalibrasi sensor level (fit raw → cm, simpan ke EEPROM)
  logger_plant.m             Logger serial umum + mode uji noise
data/                        Data uji/log CSV (belum ada isinya)
docs/
  draf/                      Draf BAB I–II dan paper Semhas
  hardware/                  Skematik, konfigurasi pin, ukuran kerangka
  cad/                       Model STEP rakitan plant
```

## Catatan

- Belum diunggah: firmware **v2.2** (filter lonjakan HX710B), `analisis_uji_kuras.m` **v4**, dan file data CSV hasil uji.
- `logger_plant.m` dan `kalibrasi_sensor.m` menyimpan hasil ke folder `data_plant/` relatif terhadap folder kerja MATLAB. Pindahkan CSV yang ingin disimpan ke `data/`.
- Sebelum menjalankan MATLAB, tutup Serial Monitor Arduino IDE (port COM hanya bisa dipakai satu program).
