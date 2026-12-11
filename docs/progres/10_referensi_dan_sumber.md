# 10 · Referensi & Lokasi Sumber

## 15 referensi yang di-ACC (13 Okt 2026; 13 luar negeri + 2 dalam negeri)

| # | Referensi | Tautan |
|---|---|---|
| 1 | Kennedy & Eberhart, 1995: Particle Swarm Optimization | https://doi.org/10.1109/icnn.1995.488968 |
| 2 | Wang dkk., 2017: PSO overview | https://doi.org/10.1007/s00500-016-2474-6 |
| 3 | Shami dkk., 2022: PSO survey | https://doi.org/10.1109/access.2022.3142859 |
| 4 | Seyyed Esmaeili dkk., 2021: LMI H2 vertical coupled-tank | https://doi.org/10.4018/ijsda.20211001.oa14 |
| 5 | Muntaser dkk., 2021: coupled tank PID & fuzzy | https://doi.org/10.48550/arxiv.2112.15506 |
| 6 | Rumbo-Morales dkk., 2023: fractional PID two-tank | https://doi.org/10.3390/math11122651 |
| 7 | Yesil dkk., 2025: microcontroller coupled-tank FL & FLC | https://doi.org/10.3390/s25051279 |
| 8 | Parlindungan dkk., 2022 (DN): PI-D & fuzzy | https://doi.org/10.26760/elkomika.v10i2.350 |
| 9 | Kartika dkk., 2025 (DN): PID dua tangki | https://doi.org/10.33019/electron.v6i1.243 |
| 10 | Shi dkk., 2023: improved PSO PID | https://doi.org/10.1088/1742-6596/2493/1/012005 |
| 11 | Vincent dkk., 2017: PSO-PID two tank | https://doi.org/10.1088/1757-899x/263/5/052001 |
| 12 | Daud dkk., 2015: LQR vs PID PSO | https://doi.org/10.1109/cspa.2015.7225616 |
| 13 | Hussien dkk., 2014: PID PSO (IJSCE) | http://eprints.utem.edu.my/id/eprint/12763/1/2014_Journal_IJSCE_B2253054214.pdf |
| 14 | Singh dkk., 2017 | https://doi.org/10.1007/978-981-10-3325-4_8 |
| 15 | Yadav dkk., 2025: GA/PSO/Golden Eagle | https://doi.org/10.1109/iconecct67014.2025.11470251 |

**Celah penelitian**: referensi 11–15 (PSO-PID untuk tangki) berbasis simulasi; TA ini mengimplementasikan PSO-PID langsung pada **plant fisik vertical coupled-tank (HIL)**.

Format tabel referensi yang dipakai: Judul/Penulis/Tahun · Inti Sari · Kesamaan · Perbedaan dengan proposal. Pencarian jurnal tambahan: Consensus / Google Scholar. Kata kunci: PSO-PID coupled tank · particle swarm optimization PID level control · hardware-in-the-loop PID tuning · real-time metaheuristic controller tuning · coupled tank system identification · anti-windup velocity form PID.

## Lokasi sumber data & dokumen

| Sumber | Isi | Lokasi |
|---|---|---|
| Notion "Skripsi — PSO-PID Vertical Coupled Tank" | Tracker, keputusan, log diskusi, aturan main, BOM, fungsi komponen, anotasi referensi | https://app.notion.com/p/2dffc8a5fa394d76b54d6ea05efe985d |
| Google Docs draf BAB I–II (5 Nov) | Draf skripsi | https://docs.google.com/document/d/1LzKaw_VBke29gWfhVfu4kfW92fvJ0g2QDLRH8n3ZqfA |
| Google Sheets BOM | 54 item, Rp1.808.200 (20 Okt) | https://docs.google.com/spreadsheets/d/1g5_uNtRitVKFFcXUnqjMnWviLud5tSCb2EjcZkf9qv8 |
| Google Sheets tabel kalibrasi (R4) | Tab Tank 1, Tank 2, Log Uji C1-C4, arsip T1 23 Nov | https://docs.google.com/spreadsheets/d/1dkN5VZ8aLNWJF07SUk5zOzGWewrVedzKEUbs2plUbNs/edit |
| Google Sheets uji pompa | Uji Debit Pompa R385 + kalibrasi lama 12 Nov | https://docs.google.com/spreadsheets/d/1A0wCWlMSZWGOibDSO-3LCYe8aPBJtLKsRq3iV_Z6Ilc |
| Google Sheets "uji C" | Log safety guard C1–C4 | https://docs.google.com/spreadsheets/d/1qGrTGi7QZdYRZYH79VDGdwV6r_KZzF1nlVfW_6-Haz4/edit |
| Folder lokal laptop | `D:\UNHAS elektro\SEMESTER 8\SEMINAR SKRIPSI - REPO GITHUB\` (bukan git clone). Subfolder `pengerjaan\`: firmware v1 & v2.1, `CODING MATLAB\` (versi 20 Nov + CSV uji kuras 12–13 & 20 Nov), cap orifice (STEP/STL semua ukuran + plate 13 pcs), STEP kerangka & rakitan, BOM xlsx, draf. `matlab non pso\coupled tank\`: Simulink `coupled_tank_pid.slx` + `build_coupled_tank.m` | Laptop |
| File yang belum ditemukan di folder lokal | fw v2.2/v2.3, `kalibrasi_sensor_V3_1.m`, `tara_nol.m`, `verifikasi_T1/T2.m`, `logger_plant.m` v2.2, `analisis_uji_kuras.m` v4, CSV sejak 21 Nov | Kemungkinan di folder Downloads / folder kerja MATLAB lain |

Catatan: PDF jurnal dan skripsi teman sengaja **tidak** dimasukkan ke repo.

## Dokumen acuan

- Pedoman Tugas Akhir Universitas Hasanuddin (Des 2023).
- Template IEEE conference A4 (paper Semhas dalam bahasa Indonesia + Inggris).
- Draf BAB I–II (10 Nov) dan paper Semhas mentah: `docs/draf/`.
