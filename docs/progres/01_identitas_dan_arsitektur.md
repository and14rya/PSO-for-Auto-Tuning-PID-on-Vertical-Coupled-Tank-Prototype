# 01 · Identitas Penelitian & Arsitektur Sistem

## Identitas

| | |
|---|---|
| Judul | Implementasi Optimasi Parameter PID Menggunakan Particle Swarm Optimization untuk Pengendalian Level Air pada Vertical Coupled Tank |
| Jenis | Rancang Bangun (implementasi plant fisik) |
| Mahasiswa | Andi Muhammad Arya Syafiqih, S1 Teknik Elektro (Konsentrasi Teknik Kendali), Universitas Hasanuddin |
| Laboratorium | Laboratorium Sistem Kendali dan Instrumentasi (LSKI) |
| Software | MATLAB **R2025a** (⛔ bukan R2021a) + Global Optimization Toolbox + Control System Toolbox; Arduino IDE |
| Port Arduino | COM9 (laptop pribadi) |
| Acuan penulisan | Pedoman Tugas Akhir Unhas (Des 2023), template IEEE conference A4 (Indonesia + Inggris) untuk paper Semhas |

## Ruang lingkup & batasan

- **Hardware-in-the-Loop (HIL)**: PSO di MATLAB menala Kp, Ki, Kd **langsung pada plant fisik**, tanpa jalur simulasi paralel.
- **SISO**: masukan = duty PWM pompa → keluaran = level Tank 2 (bawah). Level Tank 1 (atas) diukur untuk model dan pengaman.
- PID standar (tanpa fuzzy/adaptive); PSO dijalankan di MATLAB; parameter PSO tetap; pengujian di lab.
- **Tidak ada pembanding** (ZN/metode lain dihapus 10 Nov 2026). Hasil dilaporkan sebagai performa gain PSO saja.
- Rentang kerja level T2: **0–20 cm**. Batas darurat: T2 24 cm (L), T1 23 cm (M).

## Titik operasi & skenario uji (dikunci)

- **Titik tuning PSO**: step level T2 **10 → 15 cm** (dikunci 13 Nov; ⛔ 6 → 10 cm). Alasan: tengah rentang 5–20 cm, T1 terisi sehingga coupling nyata, ruang duty naik/turun seimbang. Konsekuensi: T_eval lebih lama.
- **Pengujian akhir** (tanpa pembanding): setpoint T2 **5, 10, 15, 20 cm**; tracking naik/turun; disturbance rejection lewat valve gangguan T2. Metrik: **Tr, Ts, %OS, ess, IAE, ITAE**.
- Uji gangguan D1–D3 dilakukan di **setpoint 10 cm** (butuh ±73 % duty; di 15 cm butuh > U_MAX).
- Minimal **3 run PSO independen**, checkpoint tiap iterasi, laporkan best/mean/std + grafik konvergensi.

## Arsitektur (keputusan #3, dikunci 6 Nov 2026)

**PID + safety guard berjalan di Arduino**; MATLAB berperan sebagai optimizer PSO + logger + penghitung fitness.

Alasan: Ts deterministik, pengaman bekerja lokal walau laptop hang, HX710B dibaca langsung, gain hasil PSO bisa jalan mandiri tanpa laptop.

```mermaid
flowchart LR
    subgraph LAPTOP["Laptop · MATLAB R2025a"]
        PSO["PSO optimizer<br>fitness ITAE + OS + Ts + usaha kendali"]
        LOG["Logger & analisis"]
    end
    subgraph MCU["Arduino Uno R3"]
        PID["PID Ts ±0,5 s + anti-windup<br>+ safety guard"]
    end
    PSO -- "Kp, Ki, Kd, setpoint" --> PID
    PID -- "t, h1, h2, u, status" --> LOG
    LOG --> PSO
    PID -- "PWM D9 3,9 kHz" --> DRV["BTS7960"]
    DRV --> PUMP["Pompa 12 V R385"]
    PUMP --> T1["Tank 1 (atas)"]
    T1 -- "valve kopling + cap Ø3,5" --> T2["Tank 2 (bawah)<br>variabel kendali"]
    T2 -- "cap Ø3,5 (+ gangguan Ø1,8)" --> RES["Reservoir"]
    RES --> PUMP
    T1 -. "dip tube" .-> S1["MPS20N0040D + HX710B"]
    T2 -. "dip tube" .-> S2["MPS20N0040D + HX710B"]
    S1 --> PID
    S2 --> PID
```

Aliran data:
- MATLAB → Arduino: Kp, Ki, Kd, setpoint (+ heartbeat `Z` untuk watchdog).
- Arduino → MATLAB: telemetri 10 Hz `DATA,t_ms,raw1,raw2,h1,h2,duty_cmd,duty_act,status`.

> ⚠️ Saat fault, nilai h di telemetri **tertahan di nilai terakhir**. Script PID/PSO **wajib memeriksa kolom `status`**; bila ≠ 0, evaluasi partikel dihentikan/ditandai gagal.

## Estimasi ukuran PSO

`T_total = N × M × T_eval`

- Rencana awal N 12, M 20, T_eval 90 s (±6 jam) → **tidak realistis** untuk plant ini.
- Perkiraan 13 Nov (cap Ø3,5): T_eval ±6–8 menit → contoh N 8, M 10 (±8–11 jam/run).
- 11 Des: h2 open-loop butuh > 20 menit untuk steady → T_eval dicek ulang di R8 dan pilot.
- **Pilot N 5, M 5** dulu untuk mengukur T_eval aktual, lalu kunci N dan M.
