module spi_master #(
	parameter             SYS_CLK_FRQ = 100_000_000,
	parameter             DATA_WIDTH  = 8
	)(
	input                 clk,
	input                 rst_n,
	input                 start,
	input                 [2:0]frq_sel,
	input                 [DATA_WIDTH-1:0] tx_data,
	input                 miso,
	output                mosi,
	output                sclk,
	output                cs_n,
	output                [DATA_WIDTH-1:0] rx_data,
	output                transfer_done
);
	wire                  sample_tick;
	wire                  shift_tick;
	wire                  clk_gen_enable;
	wire                  shift_reg_load;
	wire                  bit_done;

	sclk_gen #(
	    .SYS_CLK_FRQ      (SYS_CLK_FRQ       )
	) u_sclk_gen (
	    .clk              (clk               ),
	    .rst_n            (rst_n             ),
	    .enable           (clk_gen_enable    ),
	    .frq_sel          (frq_sel           ),
	    .sample_tick      (sample_tick       ),
	    .shift_tick       (shift_tick        ),
	    .sclk             (sclk              )
	);

	shift_reg #(
	    .DATA_WIDTH       (DATA_WIDTH        )
	) u_shift_reg (
	    .clk              (clk               ),
	    .sclk             (sclk              ),
	    .rst_n            (rst_n             ),
	    .load             (shift_reg_load    ),
	    .tx_data          (tx_data           ),
	    .sample_tick      (sample_tick       ),
	    .shift_tick       (shift_tick        ),
	    .miso             (miso              ),
	    .mosi             (mosi              ),
	    .rx_data          (rx_data           )
	);

	bit_counter #(
	    .DATA_WIDTH       (DATA_WIDTH        )
	) u_bit_counter (
	    .clk              (clk               ),
	    .rst_n            (rst_n             ),
	    .clear            (shift_reg_load    ),
	    .count_enable     (shift_tick        ),
	    .bit_done         (bit_done          )
	);

	control_unit u_control_unit (
	    .clk              (clk               ),
	    .rst_n            (rst_n             ),
	    .start            (start             ),
	    .bit_done         (bit_done          ),
	    .clear            (shift_reg_load    ),

	    .cs_n             (cs_n              ),
	    .clk_gen_enable   (clk_gen_enable    ),
	    .shift_reg_load   (shift_reg_load    ),
	    .transfer_done    (transfer_done     )
	);

endmodule
