module shift_reg #(
	parameter DATA_WIDTH = 8
	)(
	input clk,
	input sclk,
	input rst_n,
	input load,
	input [DATA_WIDTH - 1:0]tx_data,
	input sample_tick,
	input shift_tick,
	input miso,
	output mosi,
	output reg [DATA_WIDTH - 1:0]rx_data
	);

	reg [DATA_WIDTH - 1:0]tx_shift_reg;
	reg [DATA_WIDTH - 1:0]rx_shift_reg;

	assign mosi = tx_shift_reg[DATA_WIDTH - 1];

	always @(posedge clk or negedge rst_n)
	begin
	if (!rst_n)
		begin
		tx_shift_reg <={DATA_WIDTH{1'b0}};
		end
	else if (load)
		begin
		tx_shift_reg <=tx_data;
		end
	else
		begin
		if (shift_tick)
			tx_shift_reg <= {tx_shift_reg[DATA_WIDTH - 2:0],1'b0};
		end
	end

	always @ (posedge sclk or negedge rst_n)
	begin
		if (!rst_n)
			rx_shift_reg <={DATA_WIDTH{1'b0}};
		else
		begin
			if(sample_tick)
				rx_shift_reg <= {rx_shift_reg[DATA_WIDTH - 2:0], miso};
		end
	end


always@(posedge clk or negedge rst_n)
	begin
	if (!rst_n)
		rx_data <= {DATA_WIDTH{1'b0}};
	else
		rx_data <= rx_shift_reg;
	end

endmodule
