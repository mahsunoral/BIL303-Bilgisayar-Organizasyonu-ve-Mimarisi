// ============================================================================
// BIL303 Bilgisayar Organizasyonu ve Mimarisi - 10. Hafta Laboratuvar Odevi
// testbench.sv : program_counter dogrulama testbench'i
//  - Saat periyodu 10 ns (clk her 5 ns'de terslenir -> yukselen kenarlar
//    5, 15, 25, ... ns)
//  - Odevdeki dogrulama tablosundaki girisler uygulanir ve her saat
//    vurusundan sonra pc, beklenen deger ile karsilastirilir.
// ============================================================================
`timescale 1ns/1ps

module tb_program_counter;

  // ---------------- Sinyaller (tamami logic) ----------------
  logic       clk;
  logic       rst;
  logic       en;
  logic       jump_en;
  logic [7:0] jump_addr;
  logic [7:0] pc;

  int error_count = 0;
  int pass_count  = 0;

  // ---------------- Test edilen tasarim (DUT) ----------------
  program_counter dut (
    .clk       (clk),
    .rst       (rst),
    .en        (en),
    .jump_en   (jump_en),
    .jump_addr (jump_addr),
    .pc        (pc)
  );

  // ---------------- Saat uretimi: T = 10 ns ----------------
  initial clk = 1'b0;
  always #5 clk = ~clk;

  // ---------------- Dalga formu (EPWave) ----------------
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, clk, rst, en, jump_en, jump_addr, pc);  // testbench sinyalleri
    $dumpvars(1, dut);                                     // DUT ici: pc_plus1, pc_next
  end

  // ---------------- Uyaran (stimulus) ----------------
  initial begin
    // 0 - 12 ns : Asenkron reset
    // (t = 0'da non-blocking atama: reset kenari DUT tarafindan kesin gorulur)
    rst       <= 1'b1;
    en        <= 1'b0;
    jump_en   <= 1'b0;
    jump_addr <= 8'd0;

    #12;  // t = 12 ns : reset birakilir, sayma baslar
    rst = 1'b0;
    en  = 1'b1;

    #28;  // t = 40 ns : duraklatma (4. ve 5. saat vuruslari)
    en  = 1'b0;

    #20;  // t = 60 ns : atlama (6. saat vurusunda pc <- 20)
    en        = 1'b1;
    jump_en   = 1'b1;
    jump_addr = 8'd20;

    #10;  // t = 70 ns : yeni adresten ardisil artis
    jump_en   = 1'b0;
  end

  // ---------------- Kontrol gorevi ----------------
  task automatic check(input string olay, input logic [7:0] beklenen, input string aciklama);
    if (pc === beklenen) begin
      pass_count++;
      $display("%-22s |  %b  |  %b |    %b    |    %3d    | %3d |   %3d    | DOGRU | %s",
               olay, rst, en, jump_en, jump_addr, pc, beklenen, aciklama);
    end else begin
      error_count++;
      $display("%-22s |  %b  |  %b |    %b    |    %3d    | %3d |   %3d    | HATA  | %s",
               olay, rst, en, jump_en, jump_addr, pc, beklenen, aciklama);
    end
  endtask

  // ---------------- Dogrulama senaryosu ----------------
  initial begin
    $display("==========================================================================================================");
    $display(" BIL303 - 10. Hafta Lab: program_counter Dogrulama (T_clk = 10 ns)");
    $display("==========================================================================================================");
    $display("Zaman / Olay           | rst | en | jump_en | jump_addr |  pc | beklenen | Durum | Aciklama");
    $display("-----------------------+-----+----+---------+-----------+-----+----------+-------+-------------------------");

    // 0 - 12 ns: Asenkron reset araligi (kontrol 11 ns'de)
    #11 check("0-12 ns (Baslangic)", 8'd0, "Asenkron Reset");

    // Her yukselen kenardan 1 ns sonra pc kontrol edilir
    @(posedge clk); #1 check("15 ns (1. Saat Vurusu)", 8'd1,  "Ardisil artis (PC + 1)");
    @(posedge clk); #1 check("25 ns (2. Saat Vurusu)", 8'd2,  "Ardisil artis (PC + 1)");
    @(posedge clk); #1 check("35 ns (3. Saat Vurusu)", 8'd3,  "Ardisil artis (PC + 1)");
    @(posedge clk); #1 check("45 ns (4. Saat Vurusu)", 8'd3,  "Duraklatma (en=0, sabit)");
    @(posedge clk); #1 check("55 ns (5. Saat Vurusu)", 8'd3,  "Duraklatma (en=0, sabit)");
    @(posedge clk); #1 check("65 ns (6. Saat Vurusu)", 8'd20, "Atlama (Jump -> 20)");
    @(posedge clk); #1 check("75 ns (7. Saat Vurusu)", 8'd21, "Yeni adresten artis");
    @(posedge clk); #1 check("85 ns (8. Saat Vurusu)", 8'd22, "Yeni adresten artis");

    $display("----------------------------------------------------------------------------------------------------------");
    if (error_count == 0)
      $display("SONUC: %0d/%0d kontrol DOGRU - TUM TESTLER BASARILI", pass_count, pass_count + error_count);
    else
      $display("SONUC: %0d kontrol HATALI, %0d kontrol DOGRU - TEST BASARISIZ", error_count, pass_count);
    $display("==========================================================================================================");

    #8 $finish;   // t = 94 ns
  end

endmodule
