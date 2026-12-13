module time_s(clk,rst_n,hourh);

//input [0:0]KEY;
input  clk;
input  rst_n;			
output reg hourh;

parameter  Div  = 26'd50_000_000;
parameter  Div2  = 26'd25_000_000;
parameter    DivW = 26;              
reg     [DivW-1:0] CLK_Cnt = 0;


always@(posedge clk)
	
begin
  if( !RST )
		CLK_Cnt <= 0;
		
  if( CLK_Cnt == Div2-1 )
	begin
		hourh <= 1'b0;
		CLK_Cnt <= 0;
	end
		
	CLK_Cnt <= CLK_Cnt + 1'b1;
		
end

	
endmodule