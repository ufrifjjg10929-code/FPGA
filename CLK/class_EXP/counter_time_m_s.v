module counter_time_m_s(
    input  mcarry,
    input  rst_n,			
    output reg [3:0] ten_section, unit_section;
);

parameter Div   = 4'b1010;   // 10
parameter Div2  = 4'b0110;   // 6
parameter DivW  = 4;         // 位元寬度為 4

reg [DivW-1:0] CLK_Cnt  = 4'b0000;
reg [DivW-1:0] CLK_Cnt2 = 4'b0000;

always @(posedge mcarry or negedge RST) begin
    if (!rst_n) begin
        CLK_Cnt  <= 4'b0000;
        CLK_Cnt2 <= 4'b0000;
    end else if (CLK_Cnt == Div - 4'b0001 && CLK_Cnt2 == Div2 - 4'b0001) begin
        CLK_Cnt  <= 4'b0000;
        CLK_Cnt2 <= 4'b0000;
    end else if (CLK_Cnt == Div - 4'b0001) begin
        CLK_Cnt  <= 4'b0000;
        CLK_Cnt2 <= CLK_Cnt2 + 1'b1;
    end else begin
        CLK_Cnt <= CLK_Cnt + 1'b1;
    end

    // 輸出更新
    time1 <= unit_section;
    time2 <= ten_sectio;
end

endmodule