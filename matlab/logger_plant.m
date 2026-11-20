%% logger_plant.m
% Logger umum plant Vertical Coupled-Tank — firmware coupled_tank_fw v2
% MATLAB R2025a, Arduino Uno di COM9, 115200 baud
%
% MODE = "noise" : uji R5 (B3) — pompa mati, lalu duty 30/60/90 %, masing-masing 2 menit,
%                  lalu hitung sigma_noise tiap kondisi.
%                  SEBELUM MULAI: kedua tangki diisi ±10 cm, SEMUA valve tertutup, dan
%                  selang BUANG pompa dipindah sementara ke reservoir (level tangki harus diam).
% MODE = "log"   : perekam umum. URUTAN = [duty_persen durasi_s; ...]
%                  Kosongkan URUTAN ( [] ) untuk merekam saja (pompa mati) sampai tombol STOP.
%                  Bisa dipakai untuk uji safety guard C1–C4 dan nanti uji level setimbang (R7).
%
% Firmware v2 memakai watchdog: script ini mengirim heartbeat "Z" tiap 0,5 s.
% Tombol "Stop heartbeat (uji C1)" menghentikan heartbeat -> pompa harus mati <= 2 s.
%
% Kalau error "port sedang dipakai": tutup Serial Monitor, ketik  clear all , jalankan lagi.

clear; clc;

PORT   = "COM9";
BAUD   = 115200;
FOLDER = "data_plant";
MODE   = "log";                 % "noise" atau "log"
URUTAN = [];                      % mode log, contoh: [50 60; 0 30]  (duty 50% 60 s, lalu stop 30 s)
DUTY_NOISE = [0 30 60 90];        % mode noise
DUR_NOISE  = 120;                 % detik per kondisi
SETTLE     = 10;                  % detik awal tiap kondisi yang tidak dihitung
HB_PERIOD  = 0.5;                 % detik, heartbeat ke Arduino
EKOR_FAULT = 5;                   % detik tetap merekam setelah fault (bukti pompa mati)

namaUji = input(sprintf('Nama uji (Enter = %s): ', MODE), 's');
if isempty(namaUji), namaUji = char(MODE); end
if ~exist(FOLDER, 'dir'), mkdir(FOLDER); end
stamp = string(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
base  = fullfile(FOLDER, sprintf('%s_%s', namaUji, stamp));

switch MODE
    case "noise", seg = [DUTY_NOISE(:), repmat(DUR_NOISE, numel(DUTY_NOISE), 1)];
    case "log"
        if isempty(URUTAN), seg = [0 Inf]; else, seg = URUTAN; end
    otherwise, error('MODE harus "noise" atau "log".');
end

% ---------- buka port dengan aman ----------
delete(serialportfind);
sp = serialport(PORT, BAUD);
configureTerminator(sp, "CR/LF");
sp.Timeout = 1;
pause(2.5);                       % Arduino reset saat port dibuka
flush(sp);
writeline(sp, "S"); pause(0.1);
writeline(sp, "C 0"); pause(0.2); flush(sp);

% cek firmware v2 + baca U_MAX
writeline(sp, "?");
st = bacaSampai(sp, "STATUS", 3);
if ~contains(st, "fw=2")
    delete(sp);
    error('Firmware bukan v2 (balasan: "%s"). Upload coupled_tank_fw_v2 dulu.', st);
end
umaxAwal = str2double(regexp(st, 'umax=([\d.]+)', 'tokens', 'once'));
if contains(st, "fault=") && ~contains(st, "fault=0")
    writeline(sp, "X"); pause(0.2);
end
umaxDipakai = umaxAwal;
if max(seg(:, 1)) > umaxAwal
    if MODE == "noise"
        umaxDipakai = max(seg(:, 1));
        writeline(sp, sprintf("U %g", umaxDipakai)); pause(0.2);
        fprintf('U_MAX sementara dinaikkan %g -> %g %% (dikembalikan di akhir)\n', umaxAwal, umaxDipakai);
    else
        warning('Duty %g %% di atas U_MAX %g %% -> firmware membatasi ke U_MAX.', max(seg(:, 1)), umaxAwal);
    end
end
cleanupObj = onCleanup(@() tutupPort(sp, umaxAwal, umaxDipakai));
flush(sp);

% ---------- grafik + tombol ----------
fig = figure('Name', namaUji, 'NumberTitle', 'off');
ax1 = subplot(3, 1, 1); hold(ax1, 'on'); grid(ax1, 'on'); ylabel(ax1, 'h1 Tank 1 (cm)');
ax2 = subplot(3, 1, 2); hold(ax2, 'on'); grid(ax2, 'on'); ylabel(ax2, 'h2 Tank 2 (cm)');
ax3 = subplot(3, 1, 3); hold(ax3, 'on'); grid(ax3, 'on'); ylabel(ax3, 'Duty (%)'); xlabel(ax3, 'Waktu (s)');
p1 = plot(ax1, NaN, NaN, 'b-'); p2 = plot(ax2, NaN, NaN, 'r-');
p3 = plot(ax3, NaN, NaN, 'k--'); p4 = plot(ax3, NaN, NaN, 'm-', 'LineWidth', 1.3);
legend(ax3, {'perintah', 'aktual'}, 'Location', 'northwest');
judul = title(ax1, 'Mulai...', 'Interpreter', 'none');
btnStop = uicontrol(fig, 'Style', 'pushbutton', 'String', 'STOP', 'Units', 'normalized', ...
    'Position', [0.86 0.005 0.12 0.05], 'Callback', @(src, ~) set(src, 'UserData', 1));
btnStop.UserData = 0;
btnHB = uicontrol(fig, 'Style', 'togglebutton', 'String', 'Stop heartbeat (uji C1)', ...
    'Units', 'normalized', 'Position', [0.55 0.005 0.29 0.05]);

% ---------- perekaman ----------
N = 30000; data = nan(N, 11);     % t_ms raw1 raw2 h1 h2 duty_cmd duty_act status seg seg_duty t_pc
n = 0; t0 = []; ev = strings(0, 1); tev = [];
tPC = tic; tHB = 0; hbOff = false; tFault = NaN;
catat = @(txt) deal(toc(tPC), txt);
writeline(sp, "C 1");
fprintf('Merekam ke %s.csv\n', base);

for iS = 1:size(seg, 1)
    d = seg(iS, 1); dur = seg(iS, 2);
    if d > 0, writeline(sp, sprintf("D %g", d)); else, writeline(sp, "S"); end
    [tt, tx] = catat(sprintf('segmen %d: duty %g %% selama %g s', iS, d, dur));
    tev(end + 1) = tt; ev(end + 1) = tx; fprintf('%s\n', tx); %#ok<SAGROW>
    judul.String = sprintf('%s | segmen %d/%d: duty %g %%', namaUji, iS, size(seg, 1), d);
    tSeg = tic;
    while toc(tSeg) < dur && ishandle(fig) && btnStop.UserData == 0
        % heartbeat
        if ~hbOff && toc(tPC) - tHB >= HB_PERIOD
            writeline(sp, "Z"); tHB = toc(tPC);
        end
        if ishandle(btnHB) && btnHB.Value == 1 && ~hbOff
            hbOff = true; [tt, tx] = catat('heartbeat DIHENTIKAN (uji C1)');
            tev(end + 1) = tt; ev(end + 1) = tx; fprintf('%s\n', tx); %#ok<SAGROW>
        end
        if sp.NumBytesAvailable == 0
            drawnow limitrate; pause(0.005);
            if ~isnan(tFault) && toc(tPC) - tFault > EKOR_FAULT, break; end
            continue;
        end
        b = readline(sp);
        if isempty(b), continue; end
        if startsWith(b, "DATA,")
            v = str2double(split(extractAfter(b, "DATA,"), ","));
            if numel(v) ~= 8, continue; end
            n = n + 1;
            if n > N, data = [data; nan(N, 11)]; N = 2 * N; end %#ok<AGROW>
            data(n, :) = [v.', iS, d, toc(tPC)];
            if isempty(t0), t0 = v(1); end
            if mod(n, 5) == 0
                tt = (data(1:n, 1) - t0) / 1000;
                set(p1, 'XData', tt, 'YData', data(1:n, 4)); set(p2, 'XData', tt, 'YData', data(1:n, 5));
                set(p3, 'XData', tt, 'YData', data(1:n, 6)); set(p4, 'XData', tt, 'YData', data(1:n, 7));
                drawnow limitrate;
            end
        elseif startsWith(b, "FAULT") || startsWith(b, "ERR") || startsWith(b, "WARN")
            [tt, tx] = catat(sprintf('Arduino: %s', b));
            tev(end + 1) = tt; ev(end + 1) = tx; fprintf('%s\n', tx); %#ok<SAGROW>
            if startsWith(b, "FAULT") && isnan(tFault), tFault = tt; end
        end
        if ~isnan(tFault) && toc(tPC) - tFault > EKOR_FAULT, break; end
    end
    if ~ishandle(fig) || btnStop.UserData == 1 || ~isnan(tFault), break; end
end
writeline(sp, "S"); writeline(sp, "C 0");

% ---------- simpan ----------
data = data(1:n, :);
if n == 0, error('Tidak ada baris DATA yang diterima. Cek kabel USB / firmware v2.'); end
T = array2table(data, 'VariableNames', {'t_ms', 'raw1', 'raw2', 'h1_cm', 'h2_cm', 'duty_cmd', ...
    'duty_act', 'status', 'seg', 'seg_duty', 't_pc_s'});
T.t_s = (T.t_ms - T.t_ms(1)) / 1000;
writetable(T, base + ".csv");
fid = fopen(base + "_events.txt", 'w');
for k = 1:numel(ev), fprintf(fid, '%8.2f s  %s\n', tev(k), ev(k)); end
fclose(fid);

% hasil uji C1: jeda heartbeat berhenti -> pompa mati
iHB = find(contains(ev, "heartbeat DIHENTIKAN"), 1);
if ~isempty(iHB)
    iOff = find(T.t_pc_s > tev(iHB) & T.duty_act == 0, 1);
    if ~isempty(iOff)
        fprintf('Uji C1: pompa mati %.2f s setelah heartbeat dihentikan (kriteria <= 2 s)\n', ...
            T.t_pc_s(iOff) - tev(iHB));
    end
end

% ---------- analisis noise (R5) ----------
if MODE == "noise"
    fid = fopen(base + "_hasil.txt", 'w');
    tulis = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid});
    tulis('Uji noise R5 (B3)  |  %s.csv\n', base);
    tulis('Noise = simpangan baku setelah tren linear dibuang (cm); %d s awal tiap kondisi dibuang\n', SETTLE);
    tulis('%-6s %-7s %7s %10s %10s %13s %7s\n', 'Duty', 'Sensor', 'n', 'std (cm)', 'p-p (cm)', 'std MA5 (cm)', 'glitch');
    for iS = unique(T.seg).'
        S = T(T.seg == iS, :);
        tRel = S.t_s - S.t_s(1);
        for ch = 1:2
            r = S.(sprintf('raw%d', ch)); h = S.(sprintf('h%d_cm', ch));
            valid = ~ismember(r, [-1 0 4194303 8388607 -8388608]) & abs(r) < 8.3e6 & ~isnan(h);
            pakai = valid & tRel >= SETTLE;
            x = h(pakai); tt = tRel(pakai);
            if numel(x) < 20
                tulis('%-6g T%-6d %7d  data kurang\n', S.seg_duty(1), ch, numel(x)); continue;
            end
            x = x - polyval(polyfit(tt, x, 1), tt);
            tulis('%-6g T%-6d %7d %10.4f %10.4f %13.4f %7d\n', S.seg_duty(1), ch, numel(x), ...
                std(x), max(x) - min(x), std(movmean(x, 5)), sum(~valid));
        end
    end
    fclose(fid);
end
exportgraphics(fig, base + ".png");
fprintf('\nTersimpan: %s (.csv, _events.txt, .png%s)\n', base, string(ifelse(MODE == "noise", ", _hasil.txt", "")));

% ===================== fungsi lokal =====================
function balas = bacaSampai(sp, awalan, detik)
    balas = ""; t = tic;
    while toc(t) < detik
        if sp.NumBytesAvailable == 0, pause(0.02); continue; end
        b = readline(sp);
        if isempty(b), continue; end
        if startsWith(b, awalan), balas = b; return; end
    end
end

function y = ifelse(c, a, b)
    if c, y = a; else, y = b; end
end

function tutupPort(sp, umaxAwal, umaxDipakai)
    try
        writeline(sp, "S"); writeline(sp, "C 0");
        if umaxDipakai ~= umaxAwal, writeline(sp, sprintf("U %g", umaxAwal)); pause(0.2); end
    catch
    end
    delete(sp);
end
