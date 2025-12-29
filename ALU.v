module ALU #(parameter N = 32) (    
                                       

    input  [N-1:0] A,                  
                                         // [N-1:0] -> 31'den 0'a kadar toplam 32 bitlik vay (wire) demeti.

    input  [N-1:0] B,                   

    input  [2:0] OpCode,                 // İşlem Seçici Sinyal (Operation Code)
                                         // 3 bit olduğu için 2^3 = 8 farklı işlem tanımlayabiliriz.

    output reg [N-1:0] Result,           // İşlem Sonucu
                                         // 'reg' olmasının nedeni: Bir "always" bloğu içinde değer atanacak olmasıdır.
                                         // Burada hafıza tutmaz

    output Zero                          // Durum Bayrağı 
                                         // Sonucun sıfır olup olmadığını bildirir (Branch işlemleri için).
);

    // localparam: Bu değerler modül içinde sabittir, dışarıdan değiştirilemez.
    localparam ADD    = 3'b000;          // Toplama
    localparam SUB    = 3'b001;          // Çıkarma
    localparam AND    = 3'b010;          // Mantıksal VE (AND)
    localparam XOR    = 3'b011;          // Mantıksal ÖZEL VEYA (XOR) - Farklıysa 1, aynıysa 0
    
    // Ekstra Özellikler
    localparam ADDI   = 3'b100;          // Immediate Toplama (Şimdilik normal toplama ile aynı)
    localparam SUBI   = 3'b101;          // Immediate Çıkarma (Şimdilik normal çıkarma ile aynı)


    // always @(*):
    // "A, B veya OpCode sinyallerinden HERHANGİ BİRİ değişirse bu bloğu çalıştır."
    // Bu yapı saf kombinasyonel mantık (hafızasız devre) oluşturur.
    always @(*) begin
        
        // case yapısı donanımda bir MULTIPLEXER (MUX - Seçici) devresine dönüşür.
        // OpCode sinyali, hangi işlemin sonucunun çıkışa gideceğini seçer.
        case(OpCode)
            ADD:    Result = A + B;      
            SUB:    Result = A - B;      
            AND:    Result = A & B;      // 32 adet AND kapısı paralel çalışır
            XOR:    Result = A ^ B;      // 32 adet XOR kapısı paralel çalışır
            
            ADDI:   Result = A + B;      // Sabit sayı toplama
            SUBI:   Result = A - B;      // Sabit sayı çıkarma

            default: Result = 0;         // Güvenlik: Tanımsız OpCode gelirse sonuç 0 olsun.
        endcase
    endcase
  
    // Result değiştiği ANDA Zero da güncellenir.
    // Mantık: Result içindeki tüm bitler 0 ise Zero = 1 (True) olur.
    // Donanım Karşılığı: 32 girişli devasa bir NOR kapısıdır.
    assign Zero = (Result == 0); 

endmodule
