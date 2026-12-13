module display_counter (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [2:0] state_c,
    input  wire       set_time_to_idel,  // 從設定時間切換回待機的訊號
    input  wire [23:0] set_time,         // 使用者設定的時間
    output wire [23:0] time_out          // 輸出目前時間
);

    // 狀態定義
    localparam IDEL     = 3'b001;
    localparam SET_alarm= 3'b100;

    // 秒計數器用於產生 1 秒的使能訊號
    reg [25:0] cnt;
    parameter MAX_CNT = 26'd50_000_000;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 0;
        else if (state_c == IDEL || state_c == SET_alarm)
            cnt <= (cnt == MAX_CNT - 1 || set_time_to_idel) ? 0 : cnt + 1;
    end

    wire enable_1hz = (state_c == IDEL || state_c == SET_alarm) && (cnt == MAX_CNT - 1 || set_time_to_idel);

    // 個位數最大值依據目前小時十位數決定
    wire [3:0] hour_unit_max = (display_hour_ten == 2) ? 4'd3 : 4'd9;

    // 時間暫存器
    reg [3:0] display_sec_unit, display_sec_ten;
    reg [3:0] display_min_unit, display_min_ten;
    reg [3:0] display_hour_unit, display_hour_ten;

    // 秒
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_sec_unit <= 0;
        else if (set_time_to_idel)
            display_sec_unit <= set_time[3:0];
        else if (enable_1hz)
            display_sec_unit <= (display_sec_unit == 9) ? 0 : display_sec_unit + 1;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_sec_ten <= 0;
        else if (set_time_to_idel)
            display_sec_ten <= set_time[7:4];
        else if (display_sec_unit == 9 && enable_1hz)
            display_sec_ten <= (display_sec_ten == 5) ? 0 : display_sec_ten + 1;

    // 分
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_min_unit <= 0;
        else if (set_time_to_idel)
            display_min_unit <= set_time[11:8];
        else if (display_sec_ten == 5 && display_sec_unit == 9 && enable_1hz)
            display_min_unit <= (display_min_unit == 9) ? 0 : display_min_unit + 1;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_min_ten <= 0;
        else if (set_time_to_idel)
            display_min_ten <= set_time[15:12];
        else if (display_min_unit == 9 && display_sec_ten == 5 && display_sec_unit == 9 && enable_1hz)
            display_min_ten <= (display_min_ten == 5) ? 0 : display_min_ten + 1;

    // 小時
    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_hour_unit <= 0;
        else if (set_time_to_idel)
            display_hour_unit <= set_time[19:16];
        else if (display_min_ten == 5 && display_min_unit == 9 &&
                 display_sec_ten == 5 && display_sec_unit == 9 && enable_1hz)
            display_hour_unit <= (display_hour_unit == hour_unit_max) ? 0 : display_hour_unit + 1;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)
            display_hour_ten <= 0;
        else if (set_time_to_idel)
            display_hour_ten <= set_time[23:20];
        else if (display_hour_unit == hour_unit_max && display_min_ten == 5 && display_min_unit == 9 &&
                 display_sec_ten == 5 && display_sec_unit == 9 && enable_1hz)
            display_hour_ten <= (display_hour_ten == 2) ? 0 : display_hour_ten + 1;

    assign time_out = {
        display_hour_ten,
        display_hour_unit,
        display_min_ten,
        display_min_unit,
        display_sec_ten,
        display_sec_unit
    };

endmodule