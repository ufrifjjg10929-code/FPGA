module seg_display_ctrl_dp (
    input  wire        clk,           // 時鐘
    input  wire        rst_n,         // 非同步重置
	 input  wire [23:0] time_out,
    output reg  [7:0]  seg,           // 七段顯示器段訊號（含 dp)
	 output reg  [5:0]  seg_sel        // 位選訊號
);
    
	 
	 
	 wire [3:0] bcd0 = time_out[3:0];// 最右邊數位（秒個位）
    wire [3:0] bcd1 = time_out[7:4];// 秒十位
    wire [3:0] bcd2 = time_out[11:8];// 時個位
    wire [3:0] bcd3 = time_out[15:12];// 分十位
    wire [3:0] bcd4 = time_out[19:16];// 時個位
    wire [3:0] bcd5 = time_out[23:20];// 時十位
	 
	 
	 // 掃描控制(每 100μs 掃描一位數字)
    reg [15:0] scan_cnt;
    reg [2:0]  scan_sel;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scan_cnt <= 0;
            scan_sel <= 0;
        end else begin
            scan_cnt <= scan_cnt + 1;
            if (scan_cnt == 16'd5000) begin
                scan_cnt <= 0;
                scan_sel <= scan_sel + 1;
                if (scan_sel == 3'd5)
                    scan_sel <= 0;
            end
        end
    end

    // 選取當前 BCD 值(dot_bit)每一位的小數點控制（0=亮，1=滅）DE10
    reg [3:0] bcd_val;
    reg       dot_bit;
    always @(*) begin
        case (scan_sel)
            3'd0: begin bcd_val = bcd0; dot_bit = 1'b1; end//s_unit
            3'd1: begin bcd_val = bcd1; dot_bit = 1'b1; end//s_carry
            3'd2: begin bcd_val = bcd2; dot_bit = 1'b0; end//m_unit
            3'd3: begin bcd_val = bcd3; dot_bit = 1'b1; end//m_carry
            3'd4: begin bcd_val = bcd4; dot_bit = 1'b0; end//h_unit
            3'd5: begin bcd_val = bcd5; dot_bit = 1'b1; end//h_carry
            default: begin bcd_val = 4'd0; dot_bit = 1'b0; end
        endcase
    end

    // 段碼轉換（7 段 + 小數點）
    reg [6:0] seg7;
    always @(*) begin
        case (bcd_val)
            4'd0: seg7 = 7'b100_0000;
            4'd1: seg7 = 7'b111_1001;
            4'd2: seg7 = 7'b010_0100;
            4'd3: seg7 = 7'b011_0000;
            4'd4: seg7 = 7'b001_1001;
            4'd5: seg7 = 7'b001_0010;
            4'd6: seg7 = 7'b000_0010;
            4'd7: seg7 = 7'b111_1000;
            4'd8: seg7 = 7'b000_0000;
            4'd9: seg7 = 7'b001_0000;
            default: seg7 = 7'b111_1111;//all_black
        endcase
    end

    // 加入小數點
    always @(*) begin
        seg = {dot_bit, seg7};  
    end

    // 位選
    always @(*) begin
        case (scan_sel)
            3'd0: seg_sel = 6'b11_1110;
            3'd1: seg_sel = 6'b11_1101;
            3'd2: seg_sel = 6'b11_1011;
            3'd3: seg_sel = 6'b11_0111;
            3'd4: seg_sel = 6'b10_1111;
            3'd5: seg_sel = 6'b01_1111;
            default: seg_sel = 6'b11_1111;
        endcase
    end
endmodule//00100011/00010101/00101001