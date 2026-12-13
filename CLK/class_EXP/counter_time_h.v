module counter_time_h(mcarry,rst_n,time1,time2);

input  mcarry;
input  rst_n;			
output reg [3:0]hr_ten,hr_unit;

parameter  Div  = 4'b0010;//2
parameter  Div2  = 4'b0100;//4
parameter  Div3  = 4'b1010;//10
parameter    DivW = 4;
              
reg     [DivW-1:0] CLK_ten, CLK_unit = 4'b0000;


always@(posedge mcarry)
begin
//	if (CLK_Cnt == Div-1 &&  CLK_Cnt2 == Div2-1)
if (!RST) begin
	CLK_ten <= 4'b0000;
	CLK_unit <= 4'b0000;
	end
	else if (CLK_ten == Div &&  CLK_unit == Div2-4'b0001)//2,3
		begin
         CLK_ten <= 4'b0000;
			CLK_unit <= 4'b0000;
		end

		
//	else if( CLK_Cnt == Div-1 )
	else if( CLK_unit == Div3-4'b0001 )
		begin
			CLK_unit <= 4'b0000;
			CLK_ten <= CLK_ten + 1'b1;
		end
		
	else
		begin
			CLK_unit <= CLK_unit + 1'b1;
		end
	
	hr_ten <= CLK_ten ;
	hr_unit <= CLK_unit ;			
end

	
endmodule