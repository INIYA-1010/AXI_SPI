//==============================================================================
// File Name    : axi4_lite_slave.v
// Block Name   : axi4_lite_slave
// Project      : work
// Project Root : /home/nova/Projects/AXI_PC/work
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

module axi4_lite_slave #(
	parameter                        ADDR_WIDTH = 32,
	parameter                        DATA_WIDTH = 32
	)(
	// Global
	input  wire                      ACLK,
	input  wire                      ARESETn,

	// AXI Write Address
	input  wire                      AWVALID,
	input  wire [ADDR_WIDTH-1:0]     AWADDR,
	input  wire [2:0]                AWPROT,
	input  wire [1:0]                AWBURST,
	output reg                       AWREADY,

	// AXI Write Data
	input  wire                      WVALID,
	input  wire [DATA_WIDTH-1:0]     WDATA,
	input  wire [(DATA_WIDTH/8)-1:0] WSTRB,
	output reg                       WREADY,

	// AXI Write Response
	output reg                       BVALID,
	output reg  [1:0]                BRESP,
	input  wire                      BREADY,

	// AXI Read Address
	input  wire                      ARVALID,
	input  wire [ADDR_WIDTH-1:0]     ARADDR,
	input  wire [2:0]                ARPROT,
	input  wire [1:0]                ARBURST,
	output reg                       ARREADY,

	// AXI Read Data
	output reg  [DATA_WIDTH-1:0]     RDATA,
	output reg  [1:0]                RRESP,
	output reg                       RVALID,
	input  wire                      RREADY,

	// SPI Interface
	output reg                       start,
	output reg  [7:0]                tx_data,
	output reg  [2:0]                frq_sel,
	input  wire [7:0]                rx_data,
	input  wire                      transfer_done
);

	//register bank
	reg         [DATA_WIDTH - 1:0]   control_reg;
	reg         [DATA_WIDTH - 1:0]   status_reg;
	reg         [DATA_WIDTH - 1:0]   tx_reg;
	reg         [DATA_WIDTH - 1:0]   rx_reg;
	reg         [DATA_WIDTH - 1:0]   clock_reg;

	//register address map
	localparam  CONTROL_ADDR = 32'h00;
	localparam  STATUS_ADDR  = 32'h04;
	localparam  TXDATA_ADDR  = 32'h08;
	localparam  RXDATA_ADDR  = 32'h0C;
	localparam  CLOCK_ADDR   = 32'h10;

	always @(posedge ACLK or negedge ARESETn)
	begin
	if(!ARESETn)
	begin
	    AWREADY       <= 1'b0;
	    WREADY        <= 1'b0;
	    BVALID        <= 1'b0;
	    BRESP         <= 2'b00;

	    control_reg   <= 32'd0;
	    status_reg    <= 32'd0;
	    tx_reg        <= 32'd0;
	    rx_reg        <= 32'd0;
	    clock_reg     <= 32'd0;

	    start         <= 1'b0;
	    tx_data       <= 8'd0;
	    frq_sel       <= 3'd0;
	end
        else
	begin

	    AWREADY       <= 1'b0;
	    WREADY        <= 1'b0;

	    if(AWVALID && WVALID && !AWREADY && !WREADY )
	    begin
	        AWREADY <= 1'b1;
	    end

	    if(WVALID && !WREADY)
	    begin
	        WREADY <= 1'b1;
	    start         <= 1'b0;


	        case(AWADDR)

	            CONTROL_ADDR:
		    begin
	                control_reg <= WDATA;
			start       <= WDATA[0];
		    end

	            TXDATA_ADDR:
	                tx_reg <= WDATA;

	            CLOCK_ADDR:
	                clock_reg <= WDATA;

	            default:
	                ;
	        endcase

	        BVALID <= 1'b1;
	        BRESP  <= 2'b00;
	    end

		if(BVALID && BREADY)
		        tx_data <= tx_reg[7:0];

	        	frq_sel <= clock_reg[2:0];


		if (transfer_done)
		begin
			status_reg[0] <= 1'b1;
			rx_reg[7:0]   <= rx_data;
		end
		else
		begin
		status_reg[0] <= 1'b0;
		end
	    end
	end


	//read data channnel
	always @(posedge ACLK )
	begin
	if (!ARESETn)
	begin
	    ARREADY <= 1'b0;
	    RVALID  <= 1'b0;
	    RRESP   <= 2'b00;
	    RDATA   <= 32'd0;
	end
	else
	begin

	if (ARVALID && !ARREADY && !RVALID)
	begin
		ARREADY <= 1'b1;

	    case(ARADDR)

	        CONTROL_ADDR:
	            RDATA <= control_reg;

	        STATUS_ADDR:
	            RDATA <= status_reg;

	        TXDATA_ADDR:
	            RDATA <= tx_reg;

	        RXDATA_ADDR:
	            RDATA <= rx_reg;

	        CLOCK_ADDR:
	            RDATA <= clock_reg;

	        default:
	            RDATA <= 32'h00;

	    endcase

	    RVALID <= 1'b1;
	    RRESP  <= 2'b00;
	end

	else if (ARREADY)
		ARREADY <= 1'b0;

	// read response complete
	else if (RVALID && RREADY)
		begin
		RVALID <= 1'b0;
		end
	end
	end
endmodule

