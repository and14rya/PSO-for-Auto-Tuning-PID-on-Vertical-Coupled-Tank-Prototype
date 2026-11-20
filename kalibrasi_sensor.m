%% kalibrasi_sensor.m
% Kalibrasi sensor level (HX710B + MPS20N0040D, metode dip tube) — firmware coupled_tank_fw v2
% MATLAB R2025a, Arduino Uno di COM9, 115200 baud
%
% Model: raw = s*h + r0  ->  h = (raw - r0)/s      (h = level mistar dari DASAR DALAM tangki, cm)
%
% Cara pakai:
%   1. TUTUP Serial Monitor Arduino IDE. Pompa tidak dipakai (script mengirim S).
%   2. Jalankan script, pilih tangki 1 atau 2.
%   3. Tiap titik: isi tangki sampai level yang diminta, tunggu air tenang ±10 s,
%      baca mistar, ketik angkanya. Script mengambil rata-rata 50 sampel.
%   4. Di akhir: hasil fit, grafik, file CSV/MAT/PNG, dan perintah K untuk EEPROM.
%   5. Setelah K disimpan: verifikasi 3 titik (kriteria |error| <= 0,2 cm).
%
% Kalau error "port sedang dipakai": tutup Serial Monitor, ketik  clear all , jalankan lagi.

clear; clc;

PORT   = "COM9";
BAUD   = 115200;
FOLDER = "data_kalibrasi";
NAVG   = 50;                                  % sampel per titik
TITIK_DASAR    = [3 5 7 9 11 13 15 17 20 23]; % 10 titik 3–23 cm
TITIK_RAPAT_T2 = [12.5 13.5 14.5];            % titik rapat khusus Tank 2 (loncatan ±13,5 cm)
TITIK_VERIF    = [8 14 19];                   % verifikasi setelah K disimpan
BATAS_VERIF    = 0.2;                         % cm
STD_WARN       = 3000;                        % count; std di atas ini = air belum tenang

tangki = input('Tangki yang dikalibrasi (1 atau 2): ');
if ~ismember(tangki, [1 2]), error('Pilih 1 atau 2.'); end
if tangki == 2
    rencana = sort([TITIK_DASAR TITIK_RAPAT_T2]);
else
    rencana = TITIK_DASAR;
end
rapat = (tangki == 2) & ismember(rencana, TITIK_RAPAT_T2);

if ~exist(FOLDER, 'dir'), mkdir(FOLDER); end
stamp = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
base  = fullfile(FOLDER, sprintf('kalibrasi_T%d_%s', tangki, stamp));

% ---------- buka port dengan aman ----------
delete(serialportfind);
sp = serialport(PORT, BAUD);
configureTerminator(sp, "CR/LF");
sp.Timeout = 2;
cleanupObj = onCleanup(@() tutupPort(sp));
pause(2.5);                     % Arduino reset saat port dibuka
flush(sp);
kirim(sp, "S"); kirim(sp, "C 0");
pause(0.3); flush(sp);

% ---------- pengukuran ----------
data = [];                      % [no level raw_mean raw_std n rapat]
k = 0;
i = 1;
while i <= numel(rencana)
    L = rencana(i);
    tag = ""; if rapat(i), tag = "  (titik rapat)"; end
    fprintf('\nTitik %d/%d: isi Tank %d sampai ±%.1f cm%s, tunggu air tenang ±10 s.\n', ...
        i, numel(rencana), tangki, L, tag);
    s = input(sprintf('  Level mistar (Enter = %.1f, s = lewati, q = selesai): ', L), 's');
    if strcmpi(s, 'q'), break; end
    if strcmpi(s, 's'), i = i + 1; continue; end
    if isempty(s), h = L; else, h = str2double(strrep(s, ',', '.')); end
    if isnan(h), disp('  Angka tidak valid, ulangi.'); continue; end

    [m, sd, n, ok] = ambilRata(sp, tangki, NAVG);
    if ~ok, disp('  Gagal membaca AVG (cek kabel sensor), ulangi titik ini.'); continue; end
    fprintf('  raw rata-rata = %.1f, std = %.1f (n = %d)\n', m, sd, n);
    if sd > STD_WARN
        u = input('  Std besar (air belum tenang?). Ulangi titik ini? (y/n): ', 's');
        if strcmpi(u, 'y'), continue; end
    end
    k = k + 1;
    data(k, :) = [k h m sd n rapat(i)]; %#ok<AGROW>
    i = i + 1;
end
while true
    s = input('\nTambah titik lain? Ketik level mistar (Enter = tidak): ', 's');
    if isempty(s), break; end
    h = str2double(strrep(s, ',', '.'));
    if isnan(h), continue; end
    [m, sd, n, ok] = ambilRata(sp, tangki, NAVG);
    if ~ok, disp('  Gagal membaca AVG.'); continue; end
    fprintf('  raw rata-rata = %.1f, std = %.1f (n = %d)\n', m, sd, n);
    k = k + 1;
    data(k, :) = [k h m sd n (tangki == 2 && h >= 12 && h <= 15)]; %#ok<AGROW>
end
if k < 3, error('Data kurang dari 3 titik, kalibrasi dibatalkan.'); end

% ---------- fit ----------
hh = data(:, 2); rr = data(:, 3);
p  = polyfit(hh, rr, 1);
sK = p(1); r0K = p(2);
hfit = (rr - r0K) / sK;
err  = hfit - hh;
R2   = 1 - sum((rr - polyval(p, hh)).^2) / sum((rr - mean(rr)).^2);
[errMax, iMax] = max(abs(err));

T = array2table([data(:, 1), repmat(tangki, k, 1), data(:, 2:5), data(:, 6), hfit, err], ...
    'VariableNames', {'no', 'tangki', 'level_mistar_cm', 'raw_mean', 'raw_std', 'n', ...
                      'titik_rapat', 'h_fit_cm', 'error_cm'});
T = sortrows(T, 'level_mistar_cm');
writetable(T, base + ".csv");

fprintf('\n===== HASIL KALIBRASI TANK %d =====\n', tangki);
fprintf('s  = %.3f count/cm\nr0 = %.1f count\nR² = %.5f\n', sK, r0K, R2);
fprintf('Error maks = %.3f cm (di level %.2f cm)\n', errMax, hh(iMax));
disp(T);

% cek loncatan Tank 2 di sekitar 13,5 cm
if tangki == 2
    Ts = T(T.level_mistar_cm >= 11 & T.level_mistar_cm <= 16, :);
    if height(Ts) >= 2
        lompat = max(abs(diff(Ts.error_cm)));
        fprintf('Perubahan error antar titik 11–16 cm: maks %.3f cm', lompat);
        if lompat > 0.3, fprintf('  -> MASIH ADA LONCATAN, cek dip tube Tank 2\n');
        else, fprintf('  -> tidak ada loncatan berarti\n'); end
    end
end

% ---------- grafik ----------
fig = figure('Name', sprintf('Kalibrasi Tank %d', tangki), 'NumberTitle', 'off');
subplot(2, 1, 1);
plot(T.level_mistar_cm, T.raw_mean, 'bo', 'MarkerFaceColor', 'b'); hold on; grid on;
hx = linspace(0, max(hh) + 1, 50);
plot(hx, polyval(p, hx), 'r-', 'LineWidth', 1.2);
if any(T.titik_rapat)
    plot(T.level_mistar_cm(T.titik_rapat == 1), T.raw_mean(T.titik_rapat == 1), 'ms', 'MarkerSize', 9);
end
xlabel('Level mistar (cm)'); ylabel('Raw (count)');
title(sprintf('Tank %d: raw = %.3f·h + %.1f   (R² = %.5f)', tangki, sK, r0K, R2), 'Interpreter', 'none');
subplot(2, 1, 2);
stem(T.level_mistar_cm, T.error_cm, 'filled'); hold on; grid on;
yline([-BATAS_VERIF BATAS_VERIF], 'r--');
xlabel('Level mistar (cm)'); ylabel('Error h_{fit} − h (cm)');
title(sprintf('Residual, error maks %.3f cm', errMax));
exportgraphics(fig, base + ".png");

% ---------- simpan ke EEPROM ----------
cmdK = sprintf("K %d %.3f %.1f", tangki, sK, r0K);
fprintf('\nPerintah EEPROM: %s\n', cmdK);
hasilVerif = table();
u = input('Simpan ke EEPROM Arduino sekarang? (y/n): ', 's');
if strcmpi(u, 'y')
    flush(sp);
    writeline(sp, cmdK);
    balas = bacaSampai(sp, "OK K", 3);
    if balas == "", disp('PERINGATAN: tidak ada balasan OK K. Cek dengan perintah ? di Serial Monitor.');
    else, fprintf('Arduino: %s\n', balas); end

    % ---------- verifikasi 3 titik ----------
    fprintf('\n===== VERIFIKASI (kriteria |error| <= %.1f cm) =====\n', BATAS_VERIF);
    V = [];
    for L = TITIK_VERIF
        s = input(sprintf('Isi Tank %d sampai ±%.0f cm, ketik level mistar (Enter = %.0f, s = lewati): ', ...
            tangki, L, L), 's');
        if strcmpi(s, 's'), continue; end
        if isempty(s), h = L; else, h = str2double(strrep(s, ',', '.')); end
        [m, ~, ~, ok] = ambilRata(sp, tangki, NAVG);
        if ~ok, disp('  Gagal membaca AVG.'); continue; end
        hs = (m - r0K) / sK;
        lolos = abs(hs - h) <= BATAS_VERIF;
        V(end + 1, :) = [h m hs hs - h lolos]; %#ok<AGROW>
        if lolos, ket = "LOLOS"; else, ket = "TIDAK LOLOS"; end
        fprintf('  mistar %.2f cm, sensor %.3f cm, error %+.3f cm -> %s\n', h, hs, hs - h, ket);
    end
    if ~isempty(V)
        hasilVerif = array2table(V, 'VariableNames', ...
            {'level_mistar_cm', 'raw_mean', 'h_sensor_cm', 'error_cm', 'lolos'});
        writetable(hasilVerif, base + "_verifikasi.csv");
    end
end

save(base + ".mat", 'T', 'sK', 'r0K', 'R2', 'errMax', 'cmdK', 'hasilVerif', 'tangki');
fid = fopen(base + "_hasil.txt", 'w');
fprintf(fid, 'Kalibrasi Tank %d  |  %s\n', tangki, stamp);
fprintf(fid, 's = %.3f count/cm\nr0 = %.1f\nR2 = %.5f\nerror maks = %.3f cm\nperintah = %s\n', ...
    sK, r0K, R2, errMax, cmdK);
if ~isempty(hasilVerif)
    fprintf(fid, 'verifikasi: %d dari %d titik lolos (|error| <= %.1f cm)\n', ...
        sum(hasilVerif.lolos), height(hasilVerif), BATAS_VERIF);
end
fclose(fid);
fprintf('\nFile tersimpan: %s (.csv, .png, .mat, _hasil.txt)\n', base);

% ===================== fungsi lokal =====================
function kirim(sp, s)
    writeline(sp, s); pause(0.15);
end

function [m, sd, n, ok] = ambilRata(sp, tangki, N)
    m = NaN; sd = NaN; n = 0; ok = false;
    flush(sp);
    writeline(sp, sprintf("A %d", N));
    batas = N * 0.15 + 8;
    t = tic;
    while toc(t) < batas
        if sp.NumBytesAvailable == 0, pause(0.02); continue; end
        b = readline(sp);
        if isempty(b), continue; end
        if startsWith(b, "AVG,")
            v = str2double(split(extractAfter(b, "AVG,"), ","));
            if numel(v) == 5
                n = v(1); m = v(2 * tangki); sd = v(2 * tangki + 1); ok = true;
            end
            return;
        elseif startsWith(b, "ERR A")
            fprintf('  Arduino: %s\n', b); return;
        elseif startsWith(b, "FAULT")
            fprintf('  Arduino: %s (pompa tetap mati, kalibrasi tetap jalan)\n', b);
        end
    end
end

function balas = bacaSampai(sp, awalan, detik)
    balas = ""; t = tic;
    while toc(t) < detik
        if sp.NumBytesAvailable == 0, pause(0.02); continue; end
        b = readline(sp);
        if isempty(b), continue; end
        if startsWith(b, awalan), balas = b; return; end
    end
end

function tutupPort(sp)
    try
        writeline(sp, "S"); writeline(sp, "C 0");
    catch
    end
    delete(sp);
end
