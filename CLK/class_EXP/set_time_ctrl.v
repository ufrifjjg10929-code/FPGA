module set_time_ctrl (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [2:0] state_c,
    input  wire [2:0] key,
    input  wire [5:0] select_seg,
    output wire [23:0] set_time_out
);

    // 記錄設定的時間值
    reg [3:0] set_sec_unit, set_sec_ten;
    reg [3:0] set_min_unit, set_min_ten;
    reg [3:0] set_hr_unit,  set_hr_ten;

    // 時間設置條件判定
    wire set_mode = (state_c == 3'b010);  // SET_TIME

    // 可重用的計數邏輯 task
    task auto_count;
        input       cond;
        input [3:0] max_val;
        inout [3:0] counter;
        begin
            if (cond) begin
                if (counter == max_val)
                    counter <= 0;
                else
                    counter <= counter + 1;
            end
        end
    endtask

    // 小時設定（處理 24 小時進位）
    task hour_setting;
        input cond;
        inout [3:0] hr_unit;
        inout [3:0] hr_ten;
        begin
            if (cond) begin
                if (hr_ten == 2) begin
                    if (hr_unit == 3) begin
                        hr_unit <= 0;
                        hr_ten <= 0;
                    end else begin
                        hr_unit <= hr_unit + 1;
                    end
                end else begin
                    if (hr_unit == 9) begin
                        hr_unit <= 0;
                        hr_ten <= hr_ten + 1;
                    end else begin
                        hr_unit <= hr_unit + 1;
                    end
                end
            end
        end
    endtask

    // 設定秒/分（unit & ten）
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            set_sec_unit <= 0;
            set_sec_ten  <= 0;
            set_min_unit <= 0;
            set_min_ten  <= 0;
        end else begin
            auto_count(set_mode && select_seg == 6'b111110 && key[1], 9, set_sec_unit);
            auto_count(set_mode && select_seg == 6'b111101 && key[1], 5, set_sec_ten);
            auto_count(set_mode && select_seg == 6'b111011 && key[1], 9, set_min_unit);
            auto_count(set_mode && select_seg == 6'b110111 && key[1], 5, set_min_ten);
        end
    end

    // 設定小時
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            set_hr_unit <= 0;
            set_hr_ten  <= 0;
        end else begin
            hour_setting(set_mode && key[1], set_hr_unit, set_hr_ten);
        end
    end

    // 輸出格式：{hr_ten, hr_unit, min_ten, min_unit, sec_ten, sec_unit}
    assign set_time_out = {set_hr_ten, set_hr_unit, set_min_ten, set_min_unit, set_sec_ten, set_sec_unit};

endmodule