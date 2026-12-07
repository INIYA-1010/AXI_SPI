module tb_top;
	parameter DATA_WIDTH = 8;
	reg clk;
	reg rst_n;
	reg start;
	reg [2:0]frq_sel;
	reg [DATA_WIDTH-1:0]tx_data;
	wire miso;
	wire mosi;
	wire sclk;
	wire cs_n;
	wire [DATA_WIDTH-1:0]rx_data;
	wire transfer_done;

spi_master #(
	.SYS_CLK_FRQ(100_000_000),
	.DATA_WIDTH(8)
	) dut(
	.clk(clk),
	.rst_n(rst_n),
	.start(start),
	.frq_sel(frq_sel),
	.tx_data(tx_data),
	.miso(miso),
	.mosi(mosi),
	.sclk(sclk),
	.cs_n(cs_n),
	.rx_data(rx_data),
	.transfer_done(transfer_done));

initial
	begin
	clk = 0;
	forever #5 clk= ~clk;
	end

	assign miso = mosi;

initial
	begin
	clk = 0;
	rst_n = 0;
	start = 0;
	frq_sel = 3'b100;     
	tx_data = 8'b1010_1100;

	#10; rst_n = 1;
	#10; start = 1;
	#50; start = 0;
	
	#100; tx_data = 8'b1110_1100;
	#10; start = 1;

	#250; $finish;
	end

initial
	begin
	$monitor("T=%0t rst=%b start=%b cs=%b sclk=%b mosi=%b done=%b rx=%h",
	$time,rst_n,start,cs_n,sclk,mosi,transfer_done,rx_data);
	end

initial
	begin
	$dumpfile("spi_wave.vcd");
	$dumpvars(0,tb_top);
	end
endmodule

