/*
  coupled_tank_fw v2.1 — Plant Vertical Coupled-Tank (Skripsi PSO-PID)
  Arduino Uno R3 + BTS7960 (pompa R385) + 2x HX710B (sensor MPS20N0040D)

  v2.1 (20 Nov): rentang raw sah diperlebar ke ±8,3 juta (glitch -1, 0, 4194303 tetap ditolak).
  Isi v2 = v1 + A5 (pemetaan duty + rate limiter) + safety guard C1–C4.
  PID BELUM ada (menyusul di D2); tempatnya sudah disiapkan di controlStep().

  Serial: 115200 baud, line ending "Newline". Ketik H lalu Enter untuk daftar perintah.

  Pin (sama dengan v1):
    BTS7960 : R_EN=D7, L_EN=D8, RPWM=D9 (PWM 3,9 kHz), LPWM=D10 (selalu LOW), VCC=5V, GND=GND
    HX710B 1 (Tank 1): OUT=D2, SCK=D3      HX710B 2 (Tank 2): OUT=D4, SCK=D5

  Keluaran:
    DATA,t_ms,raw1,raw2,h1_cm,h2_cm,duty_cmd,duty_act,status      (10 Hz saat C 1)
    AVG,n,mean1,std1,mean2,std2
    FAULT,status,pesan            (sekali, saat fault terjadi)
    STATUS,...  /  CAL,...        (perintah ?)
  status = kode fault (bit): 0 normal, 1 watchdog, 2 h1>=batas, 4 h2>=batas,
           8 sensor 1 error, 16 sensor 2 error, 32 h1>=M (batas Tank 1)
*/

#include <EEPROM.h>

// ---------------- Pin ----------------
const uint8_t PIN_R_EN = 7;
const uint8_t PIN_L_EN = 8;
const uint8_t PIN_RPWM = 9;    // PWM pompa (Timer1)
const uint8_t PIN_LPWM = 10;   // arah mundur, selalu LOW
const uint8_t PIN_DOUT[2] = {2, 4};
const uint8_t PIN_SCK[2]  = {3, 5};
const uint8_t HX_PULSES = 25;  // 25 pulsa = input diferensial, 10 sampel/detik

// ---------------- Kalibrasi v1 (alamat 0, TIDAK diubah -> kalibrasi lama tetap terbaca) ----------------
struct Calib {
  uint16_t magic;
  float s[2];      // count per cm (0 = belum dikalibrasi)
  float r0[2];     // raw saat level 0 cm
  float hMax1;     // batas Tank 1 lewat perintah M (cm), 0 = mati
};
const uint16_t CAL_MAGIC = 0xC7A3;
Calib cal;

// ---------------- Parameter v2 (alamat 64) ----------------
struct Params {
  uint16_t magic;
  float uMax;      // batas duty atas (%)
  float rate;      // rate limiter (% per detik)
  float hLim;      // batas level darurat kedua tangki (cm)
};
const uint16_t PAR_MAGIC = 0xB2A6;
const int PAR_ADDR = 64;
Params par;

// ---------------- Konstanta safety ----------------
const float DUTY_MIN    = 30.0f;    // duty minimum saat pompa jalan (deadzone 25% + margin)
const float DUTY_ROUND  = 15.0f;    // perintah < 15% -> 0 ; 15–30% -> 30%
const uint32_t WDOG_DEFAULT_MS = 1500;   // C1: pompa mati <= 2 s
const long RAW_MIN = -8300000L;     // v2.1: rentang raw diperlebar (offset tiap modul bisa jauh berbeda,
const long RAW_MAX =  8300000L;     //       sensor 1 terbaca ±5,2 juta di 0 cm); dekat ±8388607 = jenuh
const float H_MIN_OK = -3.0f;       // rentang level wajar (cm)
const float H_MAX_OK = 35.0f;
const uint8_t  BAD_N   = 5;         // C2: 5 sampel buruk berturut-turut (0,5 s) -> fault
const uint32_t HX_TIMEOUT_MS = 500; // C2: tidak ada sampel baru 0,5 s -> fault
const uint8_t  STUCK_N = 30;        // C2: raw identik 30 sampel (3 s) -> fault (sensor macet)
const uint8_t  LVL_N   = 3;         // C3: 3 sampel berturut-turut di atas batas -> fault

// ---------------- Kode fault ----------------
const uint8_t F_WDOG = 1, F_H1 = 2, F_H2 = 4, F_S1 = 8, F_S2 = 16, F_M1 = 32;
uint8_t fault = 0;

// ---------------- State sensor ----------------
long rawSeen[2] = {0, 0};      // sampel terakhir yang diterima (termasuk glitch) -> telemetri
long raw[2] = {0, 0};          // sampel VALID terakhir -> dipakai menghitung level
bool rawValid[2] = {false, false};
uint32_t tSample[2] = {0, 0};
uint8_t badCnt[2] = {0, 0};
uint8_t stuckCnt[2] = {0, 0};
uint8_t lvlCnt[2] = {0, 0};
uint8_t m1Cnt = 0;

// ---------------- State pompa ----------------
float dutyCmd = 0.0f;          // duty yang diminta (sebelum pemetaan)
float dutyTgt = 0.0f;          // target setelah pemetaan {0} ∪ [30, U_MAX]
float dutyAct = 0.0f;          // duty aktual setelah rate limiter
uint8_t pwmNow = 0;
uint32_t tLastRamp = 0;

// ---------------- Mode kendali (disiapkan untuk PID di D2) ----------------
enum CtrlMode : uint8_t { MODE_MANUAL = 0 /*, MODE_PID = 1  (menyusul D2) */ };
CtrlMode mode = MODE_MANUAL;

// ---------------- Serial, streaming, watchdog ----------------
bool streaming = false;
uint16_t streamPeriod = 100;   // ms (10 Hz)
uint32_t tLastStream = 0;
uint32_t cmdTimeout = WDOG_DEFAULT_MS;   // aktif default, 0 = mati (tidak disimpan)
uint32_t tLastCmd = 0;

uint16_t avgTarget = 0;
uint16_t avgCount[2];
long avgRef[2];
long long avgSum[2];
long long avgSq[2];
uint32_t avgStart = 0;

char line[48];
uint8_t lineLen = 0;

// =====================================================================
bool isCalibrated(uint8_t ch) { return cal.s[ch] != 0.0f; }
float levelOf(uint8_t ch, long v) { return ((float)v - cal.r0[ch]) / cal.s[ch]; }
float levelCm(uint8_t ch) { return levelOf(ch, raw[ch]); }

void saveCal() { EEPROM.put(0, cal); }
void savePar() { EEPROM.put(PAR_ADDR, par); }

// ---------------- Pompa ----------------
void applyPwm() {
  uint8_t p = (uint8_t)(dutyAct * 2.55f + 0.5f);
  if (p != pwmNow) {
    pwmNow = p;
    analogWrite(PIN_RPWM, pwmNow);
  }
}

// A5: pemetaan duty ke {0} ∪ [30, U_MAX]
float mapDuty(float d) {
  if (d < DUTY_ROUND) return 0.0f;      // termasuk d <= 0
  if (d < DUTY_MIN) d = DUTY_MIN;       // 15–30% dibulatkan ke 30%
  if (d > par.uMax) d = par.uMax;
  return d;
}

void pumpStop() {                        // berhenti SEKETIKA (tidak lewat rate limiter)
  dutyCmd = dutyTgt = dutyAct = 0.0f;
  applyPwm();
}

// A5: rate limiter. Naik/turun maks par.rate %/s di dalam rentang [30, U_MAX].
// Start dari 0 langsung ke 30% (melewati deadzone), berhenti ke 0 seketika.
void rampStep() {
  uint32_t now = millis();
  float dt = (now - tLastRamp) / 1000.0f;
  tLastRamp = now;
  if (dutyTgt <= 0.0f) {
    dutyAct = 0.0f;
  } else {
    if (dutyAct < DUTY_MIN) dutyAct = DUTY_MIN;
    float step = par.rate * dt;
    float diff = dutyTgt - dutyAct;
    if (diff > step) diff = step;
    else if (diff < -step) diff = -step;
    dutyAct += diff;
    if (dutyAct > par.uMax) dutyAct = par.uMax;
  }
  applyPwm();
}

// ---------------- Fault (terkunci sampai perintah X) ----------------
void trip(uint8_t bit, const __FlashStringHelper *msg) {
  if (fault & bit) return;
  fault |= bit;
  pumpStop();
  Serial.print(F("FAULT,"));
  Serial.print(fault);
  Serial.print(',');
  Serial.println(msg);
}

void sensorFault(uint8_t ch, const __FlashStringHelper *msg) {
  trip(ch == 0 ? F_S1 : F_S2, msg);
}

void resetFault() {
  fault = 0;
  for (uint8_t ch = 0; ch < 2; ch++) {
    badCnt[ch] = stuckCnt[ch] = lvlCnt[ch] = 0;
    tSample[ch] = millis();
  }
  m1Cnt = 0;
  tLastCmd = millis();
  pumpStop();
}

// ---------------- HX710B ----------------
long hxRead(uint8_t ch) {     // panggil hanya saat DOUT = LOW
  uint8_t dout = PIN_DOUT[ch];
  uint8_t sck = PIN_SCK[ch];
  uint32_t v = 0;
  for (uint8_t i = 0; i < 24; i++) {
    digitalWrite(sck, HIGH);
    delayMicroseconds(1);
    v = (v << 1) | (uint32_t)digitalRead(dout);
    digitalWrite(sck, LOW);
    delayMicroseconds(1);
  }
  for (uint8_t i = 24; i < HX_PULSES; i++) {
    digitalWrite(sck, HIGH);
    delayMicroseconds(1);
    digitalWrite(sck, LOW);
    delayMicroseconds(1);
  }
  if (v & 0x800000UL) v |= 0xFF000000UL;
  return (long)v;
}

void onAvgSample(uint8_t ch) {
  if (avgTarget == 0 || avgCount[ch] >= avgTarget) return;
  if (avgCount[ch] == 0) avgRef[ch] = raw[ch];
  long d = raw[ch] - avgRef[ch];
  avgSum[ch] += d;
  avgSq[ch] += (long long)d * d;
  avgCount[ch]++;
  if (avgCount[0] >= avgTarget && avgCount[1] >= avgTarget) {
    Serial.print(F("AVG,"));
    Serial.print(avgTarget);
    for (uint8_t c = 0; c < 2; c++) {
      long long n = avgCount[c];
      float mean = (float)avgRef[c] + (float)avgSum[c] / (float)n;
      long long num = avgSq[c] * n - avgSum[c] * avgSum[c];
      float sd = (n > 1) ? sqrt((float)num / (float)(n * (n - 1))) : 0.0f;
      Serial.print(',');
      Serial.print(mean, 1);
      Serial.print(',');
      Serial.print(sd, 1);
    }
    Serial.println();
    avgTarget = 0;
  }
}

// C2 + C3: periksa setiap sampel baru
void onRawSample(uint8_t ch, long v) {
  tSample[ch] = millis();
  rawSeen[ch] = v;

  bool bad = (v == -1L || v == 0L || v == 4194303L || v == 8388607L || v == -8388608L ||
              v < RAW_MIN || v > RAW_MAX);
  if (!bad && isCalibrated(ch)) {
    float h = levelOf(ch, v);
    if (h < H_MIN_OK || h > H_MAX_OK) bad = true;
  }

  if (bad) {                                  // glitch tunggal diabaikan, level memakai nilai valid terakhir
    if (badCnt[ch] < 255) badCnt[ch]++;
    if (badCnt[ch] >= BAD_N) sensorFault(ch, F("sensor error (glitch/di luar rentang berturut-turut)"));
    return;
  }
  badCnt[ch] = 0;

  if (rawValid[ch] && v == raw[ch]) {         // nilai macet
    if (stuckCnt[ch] < 255) stuckCnt[ch]++;
    if (stuckCnt[ch] >= STUCK_N) sensorFault(ch, F("sensor macet (nilai tidak berubah)"));
  } else {
    stuckCnt[ch] = 0;
  }

  raw[ch] = v;
  rawValid[ch] = true;
  onAvgSample(ch);

  if (!isCalibrated(ch)) return;
  float h = levelCm(ch);
  if (h >= par.hLim) {                        // C3: cutoff darurat kedua tangki
    if (lvlCnt[ch] < 255) lvlCnt[ch]++;
    if (lvlCnt[ch] >= LVL_N) {
      if (ch == 0) trip(F_H1, F("level Tank 1 >= batas darurat"));
      else         trip(F_H2, F("level Tank 2 >= batas darurat"));
    }
  } else {
    lvlCnt[ch] = 0;
  }
  if (ch == 0 && cal.hMax1 > 0.0f) {          // batas Tank 1 lama (perintah M) tetap ada
    if (h >= cal.hMax1) {
      if (m1Cnt < 255) m1Cnt++;
      if (m1Cnt >= LVL_N) trip(F_M1, F("level Tank 1 >= batas M"));
    } else {
      m1Cnt = 0;
    }
  }
}

void readSensors() {
  for (uint8_t ch = 0; ch < 2; ch++) {
    if (digitalRead(PIN_DOUT[ch]) == LOW) onRawSample(ch, hxRead(ch));
    if (millis() - tSample[ch] > HX_TIMEOUT_MS) {
      sensorFault(ch, F("sensor timeout (HX710B tidak mengirim data)"));
      tSample[ch] = millis();
    }
  }
}

// C1: watchdog serial
void watchdogCheck() {
  if (cmdTimeout == 0) return;
  if ((dutyTgt > 0.0f || dutyAct > 0.0f) && millis() - tLastCmd > cmdTimeout) {
    trip(F_WDOG, F("watchdog: tidak ada perintah serial, pompa stop"));
  }
}

// Tempat PID (D2). Sekarang mode manual: dutyCmd diisi oleh perintah D/P.
void controlStep() {
  // if (mode == MODE_PID && fault == 0) { ... hitung u setiap Ts ...; dutyCmd = u; dutyTgt = mapDuty(u); }
}

// ---------------- Keluaran ----------------
void printLevel(uint8_t ch) {
  if (isCalibrated(ch) && rawValid[ch]) Serial.print(levelCm(ch), 3);
  else Serial.print(F("nan"));
}

void printData() {
  Serial.print(F("DATA,"));
  Serial.print(millis());
  Serial.print(',');
  Serial.print(rawSeen[0]);
  Serial.print(',');
  Serial.print(rawSeen[1]);
  Serial.print(',');
  printLevel(0);
  Serial.print(',');
  printLevel(1);
  Serial.print(',');
  Serial.print(dutyCmd, 1);
  Serial.print(',');
  Serial.print(dutyAct, 1);
  Serial.print(',');
  Serial.println(fault);
}

void printHelp() {
  Serial.println(F("Perintah v2 (akhiri dengan Enter):"));
  Serial.println(F("  D x      duty pompa x % -> dipetakan ke 0 atau [30, U_MAX]"));
  Serial.println(F("  P x      PWM mentah 0-255 (ikut pemetaan yang sama)"));
  Serial.println(F("  S        stop pompa seketika"));
  Serial.println(F("  R        baca sekali (1 baris DATA)"));
  Serial.println(F("  C 1/C 0  kirim DATA terus-menerus nyala/mati"));
  Serial.println(F("  T ms     periode DATA (100-5000 ms)"));
  Serial.println(F("  A n      rata-rata n sampel tiap sensor, contoh: A 50"));
  Serial.println(F("  K ch s r0  simpan kalibrasi sensor ch (1/2): raw = s*h + r0"));
  Serial.println(F("  M h      batas level Tank 1 (cm), 0 = mati"));
  Serial.println(F("  L h      batas darurat kedua tangki (cm), default 25"));
  Serial.println(F("  U x      batas duty atas U_MAX (30-100 %), default 75"));
  Serial.println(F("  G x      rate limiter (%/detik), default 10"));
  Serial.println(F("  W ms     watchdog (default 1500, 0 = mati sampai restart)"));
  Serial.println(F("  Z        ping/heartbeat (tanpa balasan)"));
  Serial.println(F("  X        reset fault"));
  Serial.println(F("  ?        status"));
}

void printStatus() {
  Serial.print(F("STATUS,fw=2.1,duty_cmd="));
  Serial.print(dutyCmd, 1);
  Serial.print(F(",duty_tgt="));
  Serial.print(dutyTgt, 1);
  Serial.print(F(",duty_act="));
  Serial.print(dutyAct, 1);
  Serial.print(F(",umax="));
  Serial.print(par.uMax, 1);
  Serial.print(F(",rate="));
  Serial.print(par.rate, 1);
  Serial.print(F(",hlim="));
  Serial.print(par.hLim, 2);
  Serial.print(F(",hmax1="));
  Serial.print(cal.hMax1, 2);
  Serial.print(F(",W="));
  Serial.print(cmdTimeout);
  Serial.print(F(",stream="));
  Serial.print(streaming ? 1 : 0);
  Serial.print(F(",T="));
  Serial.print(streamPeriod);
  Serial.print(F(",fault="));
  Serial.println(fault);
  for (uint8_t ch = 0; ch < 2; ch++) {
    Serial.print(F("CAL,"));
    Serial.print(ch + 1);
    Serial.print(F(",s="));
    Serial.print(cal.s[ch], 3);
    Serial.print(F(",r0="));
    Serial.println(cal.r0[ch], 1);
  }
}

void setDutyCmd(float d) {
  if (fault) { Serial.println(F("ERR fault aktif, kirim X untuk reset")); return; }
  dutyCmd = constrain(d, 0.0f, 100.0f);
  dutyTgt = mapDuty(dutyCmd);
  Serial.print(F("OK D,cmd="));
  Serial.print(dutyCmd, 1);
  Serial.print(F(",target="));
  Serial.println(dutyTgt, 1);
}

// ---------------- Perintah ----------------
void handleLine(char *s) {
  tLastCmd = millis();                 // setiap baris = heartbeat
  while (*s == ' ') s++;
  if (*s == '\0') return;

  char c = toupper(*s);
  char *t1 = strtok(s + 1, " ,");
  char *t2 = strtok(NULL, " ,");
  char *t3 = strtok(NULL, " ,");

  switch (c) {
    case 'D':
      if (!t1) { Serial.println(F("ERR contoh: D 60")); break; }
      setDutyCmd(atof(t1));
      break;
    case 'P':
      if (!t1) { Serial.println(F("ERR contoh: P 128")); break; }
      setDutyCmd(constrain(atoi(t1), 0, 255) / 2.55f);
      break;
    case 'S':
      pumpStop();
      Serial.println(F("OK S,pompa stop"));
      break;
    case 'R':
      printData();
      break;
    case 'C':
      streaming = (t1 && atoi(t1) != 0);
      tLastStream = millis();
      Serial.print(F("OK C,stream="));
      Serial.println(streaming ? 1 : 0);
      break;
    case 'T':
      if (!t1) { Serial.println(F("ERR contoh: T 100")); break; }
      streamPeriod = constrain(atoi(t1), 100, 5000);
      Serial.print(F("OK T,"));
      Serial.println(streamPeriod);
      break;
    case 'A': {
      int n = t1 ? atoi(t1) : 50;
      n = constrain(n, 2, 1000);
      for (uint8_t ch = 0; ch < 2; ch++) { avgCount[ch] = 0; avgSum[ch] = 0; avgSq[ch] = 0; }
      avgTarget = (uint16_t)n;
      avgStart = millis();
      Serial.print(F("OK A,n="));
      Serial.print(n);
      Serial.print(F(",tunggu ~"));
      Serial.print(n / 10 + 1);
      Serial.println(F(" s"));
      break;
    }
    case 'K': {
      int ch = t1 ? atoi(t1) : 0;
      if ((ch != 1 && ch != 2) || !t2 || !t3) { Serial.println(F("ERR contoh: K 1 81911.274 1754227.4")); break; }
      cal.s[ch - 1] = atof(t2);
      cal.r0[ch - 1] = atof(t3);
      saveCal();
      Serial.print(F("OK K,"));
      Serial.print(ch);
      Serial.print(F(",s="));
      Serial.print(cal.s[ch - 1], 3);
      Serial.print(F(",r0="));
      Serial.println(cal.r0[ch - 1], 1);
      break;
    }
    case 'M':
      if (!t1) { Serial.println(F("ERR contoh: M 24")); break; }
      cal.hMax1 = atof(t1);
      saveCal();
      Serial.print(F("OK M,hMax1="));
      Serial.println(cal.hMax1, 2);
      break;
    case 'L':
      if (!t1) { Serial.println(F("ERR contoh: L 25")); break; }
      par.hLim = constrain(atof(t1), 1.0f, 27.0f);
      savePar();
      Serial.print(F("OK L,hlim="));
      Serial.println(par.hLim, 2);
      break;
    case 'U':
      if (!t1) { Serial.println(F("ERR contoh: U 75")); break; }
      par.uMax = constrain(atof(t1), DUTY_MIN, 100.0f);
      savePar();
      dutyTgt = mapDuty(dutyCmd);
      Serial.print(F("OK U,umax="));
      Serial.println(par.uMax, 1);
      break;
    case 'G':
      if (!t1) { Serial.println(F("ERR contoh: G 10")); break; }
      par.rate = constrain(atof(t1), 1.0f, 100.0f);
      savePar();
      Serial.print(F("OK G,rate="));
      Serial.println(par.rate, 1);
      break;
    case 'W':
      cmdTimeout = t1 ? (uint32_t)atol(t1) : WDOG_DEFAULT_MS;
      Serial.print(F("OK W,"));
      Serial.print(cmdTimeout);
      if (cmdTimeout == 0) Serial.print(F(",PERINGATAN watchdog mati"));
      Serial.println();
      break;
    case 'Z':
      break;                           // heartbeat saja
    case 'X':
      resetFault();
      Serial.println(F("OK X,fault direset, duty = 0"));
      break;
    case '?':
      printStatus();
      break;
    case 'H':
      printHelp();
      break;
    default:
      Serial.println(F("ERR perintah tidak dikenal, ketik H"));
  }
}

void readSerial() {
  while (Serial.available() > 0) {
    char ch = (char)Serial.read();
    if (ch == '\n' || ch == '\r') {
      line[lineLen] = '\0';
      if (lineLen > 0) handleLine(line);
      lineLen = 0;
    } else if (lineLen < sizeof(line) - 1) {
      line[lineLen++] = ch;
    } else {
      lineLen = 0;
      Serial.println(F("ERR baris terlalu panjang"));
    }
  }
}

void avgTimeoutCheck() {
  if (avgTarget == 0) return;
  if (millis() - avgStart > (uint32_t)avgTarget * 150UL + 3000UL) {
    Serial.print(F("ERR A timeout,n1="));
    Serial.print(avgCount[0]);
    Serial.print(F(",n2="));
    Serial.println(avgCount[1]);
    avgTarget = 0;
  }
}

// ---------------- Setup & loop ----------------
void setup() {
  pinMode(PIN_R_EN, OUTPUT);
  pinMode(PIN_L_EN, OUTPUT);
  pinMode(PIN_RPWM, OUTPUT);
  pinMode(PIN_LPWM, OUTPUT);
  digitalWrite(PIN_RPWM, LOW);
  digitalWrite(PIN_LPWM, LOW);
  digitalWrite(PIN_R_EN, HIGH);
  digitalWrite(PIN_L_EN, HIGH);
  TCCR1B = (TCCR1B & 0xF8) | 0x02;     // PWM D9/D10 = 3,9 kHz (sama dengan v1)

  for (uint8_t ch = 0; ch < 2; ch++) {
    pinMode(PIN_SCK[ch], OUTPUT);
    digitalWrite(PIN_SCK[ch], LOW);
    pinMode(PIN_DOUT[ch], INPUT);
  }

  EEPROM.get(0, cal);
  if (cal.magic != CAL_MAGIC) {
    cal.magic = CAL_MAGIC;
    cal.s[0] = cal.s[1] = 0.0f;
    cal.r0[0] = cal.r0[1] = 0.0f;
    cal.hMax1 = 24.0f;
    saveCal();
  }
  EEPROM.get(PAR_ADDR, par);
  if (par.magic != PAR_MAGIC) {
    par.magic = PAR_MAGIC;
    par.uMax = 75.0f;
    par.rate = 10.0f;
    par.hLim = 25.0f;
    savePar();
  }

  uint32_t now = millis();
  tSample[0] = tSample[1] = now;
  tLastCmd = tLastRamp = now;

  Serial.begin(115200);
  Serial.println(F("READY coupled-tank fw v2.1 (ketik H untuk bantuan)"));
  printStatus();
}

void loop() {
  readSensors();
  readSerial();
  watchdogCheck();
  controlStep();
  rampStep();
  avgTimeoutCheck();

  if (streaming && millis() - tLastStream >= streamPeriod) {
    tLastStream += streamPeriod;
    if (millis() - tLastStream > streamPeriod) tLastStream = millis();
    printData();
  }
}
