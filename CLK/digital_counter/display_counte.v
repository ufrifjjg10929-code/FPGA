module display_counter (
    input  wire       clk,
    input  wire       rst_n,
    output wire [23:0] time_out          // 輸出目前時間
);

    
    // 秒計數器用於產生 1 秒的使能訊號
    reg [25:0] cnt;
    parameter MAX_CNT = 26'd50_000_000;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 0;
        else 
            cnt <= (cnt == MAX_CNT - 1 ) ? 0 : cnt + 1;
    end

    wire enable_1hz = cnt == MAX_CNT - 1 ;

    // 個位數最大值依據目前小時十位數決定
    wire [3:0] hour_unit_max = (display_hour_ten == 2) ? 4'd3 : 4'd9;

    // 時間暫存器
    reg [3:0] display_sec_unit, display_sec_ten;
    reg [3:0] display_min_unit, display_min_ten;
    reg [3:0] display_hour_unit, display_hour_ten;
	 
	 //進位訊號
	 reg display_sec_carry;
    reg display_min_carry;
    reg display_hour_carry;

    // 秒數：個位數 + 十位數 + 進位輸出
    always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
        display_sec_unit <= 0;
        display_sec_ten  <= 0;
        display_sec_carry <= 0;
    end 
	 else if (enable_1hz) begin
        if (display_sec_unit == 9) begin
            display_sec_unit <= 0;
            if (display_sec_ten == 5) begin
                display_sec_ten <= 0;
                display_sec_carry <= 1; // 60 秒進位到分鐘
            end 
				else begin
                display_sec_ten <= display_sec_ten + 1;
                display_sec_carry <= 0;
            end
        end 
		  else begin
            display_sec_unit <= display_sec_unit + 1;
            display_sec_carry <= 0;
        end
    end 
	 else begin
        display_sec_carry <= 0;
    end
	 
    // 分鐘：個位數 + 十位數 + 進位輸出
    always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
        display_min_unit <= 0;
        display_min_ten  <= 0;
        display_min_carry <= 0;
    end 
	 else if (display_sec_carry) begin
        if (display_min_unit == 9) begin
            display_min_unit <= 0;
            if (display_min_ten == 5) begin
                display_min_ten <= 0;
                display_min_carry <= 1; // 60 分進位到小時
            end else begin
                display_min_ten <= display_min_ten + 1;
                display_min_carry <= 0;
            end
        end else begin
            display_min_unit <= display_min_unit + 1;
            display_min_carry <= 0;
        end
    end else begin
        display_min_carry <= 0;
    end

    
    // 小時：個位數 + 十位數（支援 24 小時制：00–23）
   always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
        display_hour_unit <= 0;
        display_hour_ten  <= 0;
    end 
	 else if (display_min_carry) begin
        if (display_hour_unit == 9) begin
            display_hour_unit <= 0;
            display_hour_ten  <= display_hour_ten + 1;
        end 
		  else if (display_hour_ten == 2 && display_hour_unit == 3) begin
            // 23 -> 00
            display_hour_unit <= 0;
            display_hour_ten  <= 0;
        end 
		  else begin
            display_hour_unit <= display_hour_unit + 1;
            if (display_hour_ten == 2 && display_hour_unit == 3)
                display_hour_ten <= 0; // reset if over 23
        end
    end

    assign time_out = {
        display_hour_ten,
        display_hour_unit,
        display_min_ten,
        display_min_unit,
        display_sec_ten,
        display_sec_unit
    };

endmodule