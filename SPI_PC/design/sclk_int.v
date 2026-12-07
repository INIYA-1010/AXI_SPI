module sclk_gen #(
	parameter SYS_CLK_FRQ = 100_000_000
	)(
	input clk,
	input rst_n,
	input enable,
	input [2:0]frq_sel,
	output reg sample_tick,
	output reg shift_tick,
	output reg sclk
	);

	reg [31:0]count_reg;
	reg [31:0]DIVIDER_VALUE;

always@(*)
	begin
	case(frq_sel)
	    3'b000: DIVIDER_VALUE = SYS_CLK_FRQ/(2*1_000_000);
	    3'b001: DIVIDER_VALUE = SYS_CLK_FRQ/(2*5_000_000);
	    3'b010: DIVIDER_VALUE = SYS_CLK_FRQ/(2*10_000_000);
	    3'b011: DIVIDER_VALUE = SYS_CLK_FRQ/(2*25_000_000);
	    3'b100: DIVIDER_VALUE = SYS_CLK_FRQ/(2*50_000_000);
            default: DIVIDER_VALUE = SYS_CLK_FRQ/(2*5_000_000);
        endcase
	end

always @ (posedge clk or negedge rst_n)
	begin
	if(!rst_n)
		count_reg <= 16'd0;
	else if (!enable)
		count_reg <= 16'd0;
	else if (count_reg == (DIVIDER_VALUE - 1))
		count_reg <= 16'd0;
	else
		count_reg <= count_reg + 1;
	end

always @ (posedge clk or negedge rst_n)
	begin
	if (!rst_n)
	begin
		sclk <= 1'b0;
		sample_tick <= 1'b0;
		shift_tick <= 1'b0;
	end
	else if (!enable)
	begin
		sclk <= 1'b0;
		sample_tick <= 1'b0;
		shift_tick <= 1'b0;
	end
	else
	begin
		sample_tick <= 1'b0;
		shift_tick <= 1'b0;
	    if(count_reg == (DIVIDER_VALUE - 1))
	    begin
	         sclk <= ~sclk;

		 if (!sclk)
		     sample_tick <= 1'b1;
		 else
		     shift_tick <= 1'b1;
	      end
	end
end

endmodule

