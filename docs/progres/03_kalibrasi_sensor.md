# 03 · Kalibrasi Sensor Level

## Model

`raw = s·h + r0` → `h = (raw − r0) / s`
(setara `L = a·S + b` dengan `a = 1/s`, `b = −r0/s`). Kalibrasi disimpan di EEPROM Arduino lewat perintah `K ch s r0`.

## Kalibrasi yang BERLAKU (R4, sah)

| | Tank 1 (atas) | Tank 2 (bawah) |
|---|---|---|
| Tanggal / file | 7 Des 2026, `kalibrasi_T1_20261207_122407` | 3 Des 2026, `kalibrasi_T2_20261203_172418` |
| Script | `kalibrasi_sensor_V3_1.m` (titik naik + turun, koreksi drift nol), teknik ketuk | `kalibrasi_sensor_V3_1.m`, tanpa ketuk |
| s (count/cm) | **81289,330** | **89549,327** |
| r0 (saat kalibrasi) | 4960174,6 | 5830009,2 |
| Perintah EEPROM | `K 1 81289.330 4960174.6` | `K 2 89549.327 5830009.2` |
| R² | 0,99996 | 0,99906 |
| Error maks | 0,070 cm | 0,336 cm (di titik 5 cm) |
| Histeresis turun − naik | +0,062 cm (maks +0,095) | +0,273 cm (maks +0,414) |
| h_nol | 1,6023 cm | 0,9537 cm |
| Drift selama kalibrasi | +0,0017 cm/menit (dikoreksi) | +0,0002 cm/menit (dikoreksi) |
| Verifikasi | `verifikasi_T1.m` v3 (tara + ketuk) 3/3: +0,105 / +0,040 / +0,134 cm | EEPROM 3/3: −0,098 / +0,114 / −0,002 cm @ 8,05/14,05/19,17; ulang 7 Des (`verifikasi_T2.m` v3, tara) 3/3: +0,16 / +0,08 / −0,10 cm |
| Uji tahan | 15,2 cm, −0,0044 cm/menit | −0,013 cm/menit |
| File acuan tara | `data_kalibrasi/ref_nol_T1.txt` | `data_kalibrasi/ref_nol_T2.txt` |

- Kedua kalibrasi dilakukan dengan **plant di lantai**.
- **r0 diperbarui setiap sesi** oleh `tara_nol.m` (s tetap). Contoh 8 Des: r0 T1 5021466,1 (dikirim manual, tidak tercatat di `log_tara.csv`), T2 5810644,8.
- Ketidakpastian ukur akibat histeresis kapiler: T2 ±0,2–0,3 cm, T1 ±0,06 cm (dengan ketuk).
- Tanpa ketukan, verifikasi T1 hanya 1/3 (lompatan +0,47 cm antara 8–14 cm).
- Data: Google Sheet "tabel kalibrasi" (tab Tank 1, Tank 2, Log Uji C1-C4), lihat 10.

## Metodologi pengukuran (masuk BAB 3)

**Kondisi standar ruangan (24 Nov)**: AC 20 °C (⛔ 16 °C), arah angin dikunci menghadap dinding (swing/otomatis mati).
> "Seluruh pengambilan data dilakukan dengan pendingin ruangan diatur pada 20 °C dan arah aliran udara dikunci menjauhi plant (menghadap dinding), untuk meminimalkan pengaruh perubahan suhu terhadap kolom udara pada selang sensor tekanan."

Prosedur (urut sesuai tanggal ditemukan):
1. **Re-zero tiap sesi**: air di bawah ujung dip tube (atau tiup dip tube dengan spuit sampai keluar gelembung) → pasang selang → baru isi.
2. Jangan cabut selang sensor saat air di atas ujung dip tube.
3. Saat kalibrasi/verifikasi: tunggu ±1 menit tiap level, baca bawah meniskus sejajar mata, tanpa hembusan AC.
4. Sebelum kalibrasi/pengambilan data: tes diam 10 menit, rentang < 0,2 cm.
5. Re-zero T2: menguras saja tidak cukup (ujung dip tube ±1,2 cm bisa tertutup meniskus) → serap sisa air dengan spons/spuit sampai < 1 cm, outlet tertutup rapat.
6. Keringkan selang/dip tube dengan spuit; **jangan ditiup mulut** (napas lembap → butiran air di selang).
7. **(3 Des)** Selang sensor hanya masuk **±3 cm** ke dip tube; sambungan kedap udara (seal tape + lem tembak). Kalau selang masuk sampai bawah, yang mengukur adalah selang ID 2,5 mm (kapiler besar, loncatan di 13–14 cm, sensitif suhu), bukan dip tube ID 6 mm.
8. **(3 Des)** Sebelum kalibrasi wajib **uji tahan isi**: turun < 0,1 cm dalam 20 menit.
9. **(3 Des)** Tiap awal sesi jalankan `tara_nol.m` mode 1 untuk memperbarui r0.
10. Jangan menekan modul sensor.
11. **(7 Des)** Ketuk dip tube pelan 2–3× di tiap titik sebelum membaca; re-zero juga dengan ketukan setelah kuras. Histeresis ±0,2–0,27 → ±0,06 cm.
12. **(7 Des)** Nol bisa geser ±0,4–0,5 cm dalam ±30 menit saat suhu berubah → plant + AC menyala ≥ 45 menit, lalu **TARA (`tara_nol.m` mode 1, tangki [1 2]) wajib sesaat sebelum tiap pengambilan data**.
13. **(8 Des)** Saat `tara_nol`, **jawab `y`** sebelum menutup script; tanpa itu r0 baru tidak tersimpan (8 Des: T1 meleset +0,7 cm karena prompt tidak dijawab). K manual lewat Serial Monitor tidak tercatat di `log_tara.csv` → catat sendiri.
14. **(8 Des)** Nol T1 turun ±0,3 cm/jam, T2 stabil → tara T1 wajib tiap sesi. Bila terulang: uji diam 30–60 menit terisi untuk mencari penyebab.

Risiko terbuka: saat PID berjalan tidak ada ketukan → lompatan meniskus ±0,5 cm mungkin terjadi. Bila mengganggu: ujung dip tube diperlebar ("lonceng" Ø ±3 cm). Opsional: kalibrasi ulang T2 dengan teknik ketuk agar histeresis T2 turun.

## Riwayat kalibrasi (tidak berlaku, untuk BAB 3/4 & pembelajaran)

| Tanggal | Hasil | Status / penyebab |
|---|---|---|
| 12 Nov | T1 s 81911,274, r0 1754227,4, R² 0,99992, err 0,12 · T2 s 64356,884, r0 1908618,1, R² 0,99980, err 0,19; noise ±0,003 cm; verifikasi 13/15/17 cm ≤ 0,11 | ⛔ Diganti (dip tube/selang dipasang ulang saat perakitan) |
| 20 Nov | Nol sensor 1 geser jauh (raw ±5,15 jt di 0 cm → terbaca 41,8 cm) → K 1 dihapus; sensor 2 geser −0,75 cm | ⛔ Kalibrasi ulang penuh (R4) |
| 21 Nov | T1 s 78609 & 76653, verifikasi meleset ±0,3 cm | ⛔ Drift suhu AC (16 °C, siklus kompresor ±8,7 menit) |
| 23 Nov | T1 s 78817,802, r0 5044428, R² 0,9992, verifikasi 3/3 | ⛔ Tidak valid (3 Des): selang sensor T1 masuk sampai ujung bawah dip tube |
| 24 Nov | T2 dua kali: s 80367,889 (0/3) dan s 80987,258 (0/3), loncatan ±14 cm, bacaan turun 0,5–1,2 cm lebih tinggi | ⛔ Akar masalah ditemukan 3 Des: selang sensor masuk 31,6 cm sampai bawah dip tube |
| 4 Des | T1 R² 0,99914, err 0,33, lompatan meniskus 9→11 cm, verifikasi −0,70/−0,89/−0,97 | ⛔ Diganti R4 T1 7 Des (teknik ketuk) |

Tes diam/drift penting:
- 21 Nov (meja): h1 rentang 0,60 cm/13,6 menit → udara terkurung di selang terpengaruh suhu.
- 23 Nov (lantai): tes isi 17:24 rentang h1 0,15, h2 0,16 → lolos.
- 24 Nov: tes kosong T2 setelah selang dikeringkan lolos (rentang 0,050 cm; ⛔ 0,77) → penyebab butiran air.
- 24 Nov: tes diam terisi belum lolos (h1 0,36 / h2 0,28 cm, korelasi 0,85, periode ±4,5 menit = siklus AC).
- 3 Des: uji tahan T2 15 cm awalnya bocor udara di sisi dip tube (−0,7 → −0,25 cm/menit) → diperbaiki → −0,013.

R4a (tes histeresis T2) dan R4b (mitigasi drift suhu, insulasi selang) **tidak diperlukan lagi** (7 Des) karena akar masalah sudah diperbaiki dan drift tersisa ditangani dengan tara.
