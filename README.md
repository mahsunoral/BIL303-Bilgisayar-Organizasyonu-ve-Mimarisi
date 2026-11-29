# BIL303 – Bilgisayar Organizasyonu ve Mimarisi

Bilgisayar Organizasyonu ve Mimarisi dersi laboratuvar ödevleri. Tasarımlar SystemVerilog ile yazılmış, EDA Playground üzerinde simüle edilmiştir.

## Ödevler

| Hafta | Konu | Klasör |
|-------|------|--------|
| 10 | 8-Bit Yazmaç (`register_8bit`) ve Program Sayacı (`program_counter`) | [`Hafta10_Register_PC`](Hafta10_Register_PC) |

## Hafta 10 – 8-Bit Register ve Program Sayacı

**Teslim paketi** (`Hafta10_Register_PC/`):

| Dosya | İçerik |
|-------|--------|
| `design.sv` | `register_8bit` (asenkron reset, `en` ile yazma) ve `register_8bit`'i örnekleyen `program_counter` modülleri |
| `testbench.sv` | 10 ns saat periyotlu doğrulama testbench'i (`tb_program_counter`) |
| `konsol_ciktisi.txt` | EDA Playground (Aldec Riviera-PRO 2025.04) konsol çıktısı |
| `epwave_zamanlama_diyagrami.png` | EPWave zamanlama diyagramı ekran görüntüsü |

**Tasarım özeti**

- Tüm sinyallerde `logic`; ardışıl blokta `always_ff` ve `<=`; kombinasyonel bağlantılarda `assign` kullanılmıştır.
- `pc_next = jump_en ? jump_addr : (pc + 8'd1)` (2:1 MUX + toplayıcı), `pc` değeri `register_8bit` içinde saklanır.

**Doğrulama sonucu** (9/9 kontrol doğru):

| Zaman / Olay | rst | en | jump_en | jump_addr | pc |
|---|---|---|---|---|---|
| 0–12 ns (Başlangıç) | 1 | 0 | 0 | 0 | 0 |
| 15 ns (1. saat vuruşu) | 0 | 1 | 0 | 0 | 1 |
| 25 ns (2. saat vuruşu) | 0 | 1 | 0 | 0 | 2 |
| 35 ns (3. saat vuruşu) | 0 | 1 | 0 | 0 | 3 |
| 45 ns (4. saat vuruşu) | 0 | 0 | 0 | 0 | 3 |
| 55 ns (5. saat vuruşu) | 0 | 0 | 0 | 0 | 3 |
| 65 ns (6. saat vuruşu) | 0 | 1 | 1 | 20 | 20 |
| 75 ns (7. saat vuruşu) | 0 | 1 | 0 | 20 | 21 |
| 85 ns (8. saat vuruşu) | 0 | 1 | 0 | 20 | 22 |

![EPWave zamanlama diyagramı](Hafta10_Register_PC/epwave_zamanlama_diyagrami.png)
