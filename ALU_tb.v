`timescale 1ns / 1ps

module ALU_tb;

    parameter N = 32;   // ALU genişliği (32-bit)

    reg [N-1:0] A, B;   // Girişler (Bizim kontrolümüzde, hafızalı)
    reg [2:0] OpCode;   // İşlem Kodu (Biz seçiyoruz)
    wire [N-1:0] Result;// Çıkış (ALU'dan gelen sonuç)
    wire Zero;          // Bayrak (Sonuç 0 mı?)

    // 2. ALU Modülünü Bağlama (Instantiation)
    ALU #(.N(N)) uut (
        .A(A),
        .B(B),
        .OpCode(OpCode),
        .Result(Result),
        .Zero(Zero)
    );

    // 3. İşlem Kodları (Okunabilirlik için)
    localparam ADD    = 3'b000;
    localparam SUB    = 3'b001;
    localparam AND    = 3'b010;
    localparam XOR    = 3'b011;
    localparam ADDI   = 3'b100;
    localparam SUBI   = 3'b101;

    // 4. Test Senaryosu
    initial begin
        // Çıktı dosyasını oluştur (GTKWave vb. için)
        $dumpfile("ALU_test.vcd");
        $dumpvars(0, ALU_tb);

        $display("======== ALU TESTLERI BASLIYOR ========\n");
        $display("--- TEST: ADD (Toplama) ---");
        OpCode = ADD;

        // Senaryo 1.1: Standart Toplama
        A = 10; B = 20; #10; // Değerleri ver -> 10ns bekle -> Sonucu gör
        $display("%d + %d = %d | Zero=%b", A, B, Result, Zero);

        A = 100; B = 250; #10;
        $display("%d + %d = %d | Zero=%b", A, B, Result, Zero);

        // Senaryo 1.3: Zero Flag Testi (0+0)
        A = 0; B = 0; #10;
        $display("%d + %d = %d   | Zero=%b (ZERO TEST)", A, B, Result, Zero);

        $display("\n--- TEST: SUB (Cikarma) ---");
        OpCode = SUB;

        // Senaryo 2.1: Pozitif Sonuç
        A = 50; B = 10; #10;
        $display("%d - %d = %d | Zero=%b", A, B, Result, Zero);

        // Senaryo 2.2: Zero Flag Testi (Eşit sayılar)
        A = 20; B = 20; #10;
        $display("%d - %d = %d   | Zero=%b (ZERO TEST)", A, B, Result, Zero);

        // Senaryo 2.3: Negatif Sonuç (Unsigned görünür ama binary doğrudur)
        A = 10; B = 30; #10;
        // Not: $signed() fonksiyonu sonucu negatif sayı olarak görmemizi sağlar.
        $display("%d - %d = %d | Zero=%b (Negatif: %0d)", A, B, Result, Zero, $signed(Result));


        $display("\n--- TEST: AND (Mantiksal Ve) ---");
        OpCode = AND;

        A = 32'hFFFF; B = 32'h0F0F; #10; // Hexadecimal giriş
        $display("%h & %h = %h | Zero=%b", A, B, Result, Zero);


        $display("\n--- TEST: XOR (Ozel Veya) ---");
        OpCode = XOR;

        // XOR özelliği: Sayı kendisiyle XOR lanırsa 0 olur.
        A = 1234; B = 1234; #10;
        $display("%d ^ %d = %d    | Zero=%b (ZERO TEST)", A, B, Result, Zero);


        $display("\n--- BONUS: ADDI ---");
        OpCode = ADDI;

        A = 20; B = 5; #10;
        $display("%d + Imm %d = %d | Zero=%b", A, B, Result, Zero);

        $display("\n--- BONUS: SUBI ---");
        OpCode = SUBI;

        A = 90; B = 100; #10;
        $display("%d - Imm %d = %d | Zero=%b (Negatif: %0d)", A, B, Result, Zero, $signed(Result));


        $display("\n======== TUM TESTLER TAMAMLANDI ========");
        $finish; // Simülasyonu bitir
    end

endmodule