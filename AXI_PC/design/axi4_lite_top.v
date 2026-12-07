//==============================================================================
// File Name    : axi4_lite_top.v
// Block Name   : axi4_lite_top
// Project      : AXI_PC
// Project Root : /home/nova/Projects/AXI_PC
// Language     : Verilog HDL
//==============================================================================
//
// Description  :
//
//
// Dependencies :
//   None
//
// Author       : INIYAVAN
// Created On   : 14-Jul-2026
//==============================================================================
// Revision History
//------------------------------------------------------------------------------
// Version | Date        | Author     | Description
//------------------------------------------------------------------------------
// 1.0     | 14-Jul-2026 | INIYAVAN | Initial implementation
//==============================================================================

module axi4_lite_top #(
	parameter ADDR_WIDTH = 32,
	parameter DATA_WIDTH = 32,
	parameter SYS_CLK_FRQ = 100_000_000
	)(
	// Global Signals
	input wire ACLK,
	input wire ARESETn,

	// User Interface
	input wire                     start,
	input wire                     write,
	input wire [ADDR_WIDTH - 1:0]  addr,
	input wire [DATA_WIDTH - 1:0]  wr_data,
	output wire [DATA_WIDTH - 1:0] rd_data,
	output wire                    done,

	// SPI External Signals
	output wire                sclk,
	output wire                cs_n,
	output wire                mosi,
	output wire                transfer_done
);

	// AXI Signals
	// Write Address Channel
	wire                    AWVALID;
	wire [31:0]             AWADDR;
	wire [2:0]              AWPROT;
	wire [1:0]              AWBURST;
	wire                    AWREADY;

	// Write Data Channel
	wire                    WVALID;
	wire [31:0]             WDATA;
	wire [3:0]              WSTRB;
	wire                    WREADY;

	// Write Response
	wire                    BVALID;
	wire [1:0]              BRESP;
	wire                    BREADY;

	// Read Address Channel
	wire                    ARVALID;
	wire [31:0]             ARADDR;
	wire [2:0]              ARPROT;
	wire [1:0]              ARBURST;
	wire                    ARREADY;

	// Read Data Channel
	wire [31:0]             RDATA;
	wire [1:0]              RRESP;
	wire                    RVALID;
	wire                    RREADY;

	// SPI Internal Signals
	wire                    spi_start;
	wire [7:0]              spi_tx_data;
	wire [7:0]              spi_rx_data;
	wire [2:0]              spi_frq_sel;
	wire                    spi_transfer_done;
	wire                    miso;

	assign transfer_done = spi_transfer_done;

	// Loopback Connection
	assign miso = mosi;

	// AXI4-Lite Master
	axi4_lite_master #(
		.ADDR_WIDTH(ADDR_WIDTH),
		.DATA_WIDTH(DATA_WIDTH)
	) u_axi_master (
		.ACLK(ACLK),
		.ARESETn(ARESETn),

		.start(start),
		.write(write),
		.addr(addr),
		.wr_data(wr_data),

		.rd_data(rd_data),
		.done(done),

		.AWVALID(AWVALID),
		.AWADDR(AWADDR),
		.AWPROT(AWPROT),
		.AWBURST(AWBURST),
		.AWREADY(AWREADY),

		.WVALID(WVALID),
		.WDATA(WDATA),
		.WSTRB(WSTRB),
		.WREADY(WREADY),

		.BVALID(BVALID),
		.BRESP(BRESP),
		.BREADY(BREADY),

		.ARVALID(ARVALID),
		.ARADDR(ARADDR),
		.ARPROT(ARPROT),
		.ARBURST(ARBURST),
		.ARREADY(ARREADY),

		.RDATA(RDATA),
		.RRESP(RRESP),
		.RVALID(RVALID),
		.RREADY(RREADY)
	);

	// AXI4-Lite Slave
	axi4_lite_slave #(
		.ADDR_WIDTH(ADDR_WIDTH),
		.DATA_WIDTH(DATA_WIDTH)
	) u_axi_slave (
		.ACLK(ACLK),
		.ARESETn(ARESETn),

		.AWVALID(AWVALID),
		.AWADDR(AWADDR),
		.AWPROT(AWPROT),
		.AWBURST(AWBURST),
		.AWREADY(AWREADY),

		.WVALID(WVALID),
		.WDATA(WDATA),
		.WSTRB(WSTRB),
		.WREADY(WREADY),

		.BVALID(BVALID),
		.BRESP(BRESP),
		.BREADY(BREADY),

		.ARVALID(ARVALID),
		.ARADDR(ARADDR),
		.ARPROT(ARPROT),
		.ARBURST(ARBURST),
		.ARREADY(ARREADY),

		.RDATA(RDATA),
		.RRESP(RRESP),
		.RVALID(RVALID),
		.RREADY(RREADY),

		.start(spi_start),
		.tx_data(spi_tx_data),
		.frq_sel(spi_frq_sel),
		.rx_data(spi_rx_data),
		.transfer_done(spi_transfer_done)
	);

	// SPI Master
	spi_master #(
		.SYS_CLK_FRQ(SYS_CLK_FRQ),
		.DATA_WIDTH(8)
	) u_spi_master (
		.clk(ACLK),
		.rst_n(ARESETn),

		.start(spi_start),
		.frq_sel(spi_frq_sel),
		.tx_data(spi_tx_data),

		.miso(miso),
		.mosi(mosi),
		.sclk(sclk),
		.cs_n(cs_n),

		.rx_data(spi_rx_data),
		.transfer_done(spi_transfer_done)
	);

endmodule

