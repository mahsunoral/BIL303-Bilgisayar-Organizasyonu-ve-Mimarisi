// ============================================================================
// BIL303 Bilgisayar Organizasyonu ve Mimarisi - 10. Hafta Laboratuvar Odevi
// design.sv : register_8bit ve program_counter modulleri (SystemVerilog)
// ============================================================================
`timescale 1ns/1ps

// ----------------------------------------------------------------------------
// Gorev A: 8-Bit Register (register_8bit)
//  - rst = 1            : q asenkron olarak 8'd0 olur (saat beklenmez)
//  - rst = 0 ve en = 1  : saatin yukselen kenarinda d -> q
//  - en = 0             : mevcut deger korunur
// ----------------------------------------------------------------------------
module register_8bit (
  input  logic       clk,   // Saat sinyali
  input  logic       rst,   // Asenkron sifirlama (1 ise aninda sifirlar)
  input  logic       en,    // Yazma yetkisi (1 ise yeni veri yazilir)
  input  logic [7:0] d,     // 8-bit veri girisi
  output logic [7:0] q      // Saklanan 8-bit cikis
);

  always_ff @(posedge clk or posedge rst) begin
    if (rst)
      q <= 8'd0;            // Saat beklenmeden sifirlanir
    else if (en)
      q <= d;               // Saat yukselen kenarinda veri saklanir
    // en = 0 ise atama yapilmaz -> q mevcut degerini korur
  end

endmodule


// ----------------------------------------------------------------------------
// Gorev B: Program Sayaci (program_counter)
//  - pc_next = jump_en ? jump_addr : (pc + 8'd1)    (2:1 MUX + Toplayici)
//  - pc degeri, icerde orneklenen register_8bit tarafindan saklanir
// ----------------------------------------------------------------------------
module program_counter (
  input  logic       clk,        // Saat sinyali
  input  logic       rst,        // Asenkron sifirlama
  input  logic       en,         // Sayma / yazma yetkisi
  input  logic       jump_en,    // 1 ise jump_addr adresine atla
  input  logic [7:0] jump_addr,  // Atlama adresi
  output logic [7:0] pc          // Program sayaci cikisi
);

  logic [7:0] pc_plus1;   // Toplayici cikisi (pc + 1)
  logic [7:0] pc_next;    // MUX cikisi (bir sonraki adres)

  // Kombinasyonel baglantilar
  assign pc_plus1 = pc + 8'd1;                         // +1 Toplayici
  assign pc_next  = jump_en ? jump_addr : pc_plus1;    // 2:1 MUX

  // Yapisal baglanti: Gorev A'daki register_8bit modulunun orneklenmesi
  register_8bit u_pc_reg (
    .clk (clk),
    .rst (rst),
    .en  (en),
    .d   (pc_next),
    .q   (pc)
  );

endmodule
