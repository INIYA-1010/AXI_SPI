//==============================================================================
// File Name    : tb_axi4_lite_top.v
// Block Name   : tb_axi4_lite_top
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

module tb_axi4_lite_top;
	parameter 		ADDR_WIDTH=32;
	parameter 		DATA_WIDTH=32;
	parameter 		SYS_CLK_FRQ=100_000_000;

	reg 			ACLK;
	reg 			ARESETn;
	reg 			start;
	reg 			write;
	reg  [ADDR_WIDTH - 1:0] addr;
	reg  [ADDR_WIDTH - 1:0]	wr_data;
	wire [DATA_WIDTH - 1:0] rd_data;
	wire 			done;

	wire 			sclk,cs_n,mosi;
	wire 			transfer_done;

	// DUT
	axi4_lite_top #(
		 .ADDR_WIDTH	(ADDR_WIDTH),
		 .DATA_WIDTH	(DATA_WIDTH),
		 .SYS_CLK_FRQ	(SYS_CLK_FRQ)
		) DUT(
		 .ACLK		(ACLK),
		 .ARESETn	(ARESETn),
		 .start		(start),
		 .write		(write),
		 .addr		(addr),
		 .wr_data	(wr_data),
		 .rd_data	(rd_data),
		 .done		(done),
		 .sclk		(sclk),
		 .cs_n		(cs_n),
		 .mosi		(mosi),
		 .transfer_done	(transfer_done)
	);

	initial
	begin
	    ACLK=0;
	    forever #5 ACLK=~ACLK;
	end

	initial
	begin
	    ARESETn	=0;
	    start	=0;
	    write	=0;
	    addr	=0;
	    wr_data	=0;

	    #100;
	    ARESETn	=1;
	end

	// Counters
	integer 	pass_cnt;
	integer 	fail_cnt;
	integer 	test_no;

	reg	[7:0] 	tx_data;
	reg 	[1:0] 	clk_sel;

	task 		axi_write;
	input 	[31:0] 	address;
	input 	[31:0] 	data;
	begin
	    @(posedge ACLK);
	    write	<=1'b1;
	    addr	<=address;
	    wr_data	<=data;
	    start	<=1'b1;

	    @(posedge ACLK);
	    start	<=1'b0;

	    @(posedge done);
	    @(posedge ACLK);

	    write<=1'b0;

	    $display("[%0t] AXI WRITE  ADDR=%08h DATA=%08h",$time,address,data);
	end
	endtask

	task axi_read;
	input [31:0] address;
	begin
	    @(posedge ACLK);
	    write<=1'b0;
	    addr<=address;
	    start<=1'b1;

	    @(posedge ACLK);
	    start<=1'b0;

	    @(posedge done);
	    @(posedge ACLK);

	    $display("[%0t] AXI READ   ADDR=%08h DATA=%08h",$time,address,rd_data);
	end
	endtask

	initial
	begin
	    pass_cnt = 0;
	    fail_cnt = 0;
	    test_no  = 0;

	    @(posedge ARESETn);
	    repeat(5) @(posedge ACLK);

	    $display("\n==================================================");
	    $display("       RANDOMIZED AXI4-LITE SPI VERIFICATION"	   );
	    $display("====================================================");

	    for(test_no=1; test_no<=14; test_no=test_no+1)
	    begin
	        clk_sel = ($random & 32'h7fffffff)%3;
	        tx_data =  $random & 8'hFF;

	        $display("\n-----------------------------------------------");
	        $display("TEST CASE    : %0d",test_no			    );
	        $display("Clock Select : %0d",clk_sel			    );
	        $display("TX DATA      : %02h",tx_data			    );
	        $display("-------------------------------------------------");

	        $display("Configure CLOCK register");
	        axi_write(32'h10,{30'd0,clk_sel});

	        $display("Write TX register");
	        axi_write(32'h08,{24'd0,tx_data});

	        $display("Start SPI Transfer");
	        axi_write(32'h00,32'h1);

	        $display("[%0t] Waiting for transfer_done...",$time);
	        @(posedge transfer_done);
	        $display("[%0t] transfer_done asserted.",$time);

	        $display("Read STATUS");
	        axi_read(32'h04);

	        $display("Read RXDATA");
	        axi_read(32'h0C);

	        #1;

	        if(rd_data[7:0]===tx_data)
	        begin
	            pass_cnt = pass_cnt + 1;
	            $display("RESULT   : PASS");
	            $display("EXPECTED : %02h",tx_data);
	            $display("RECEIVED : %02h",rd_data[7:0]);
	        end
	        else
	        begin
	            fail_cnt = fail_cnt + 1;
	            $display("RESULT   : FAIL");
	            $display("EXPECTED : %02h",tx_data);
	            $display("RECEIVED : %02h",rd_data[7:0]);
	        end

	        $display("PASS COUNT = %0d",pass_cnt);
	        $display("FAIL COUNT = %0d",fail_cnt);
	    end

	    $display("\n==================================================");
	    $display("			FINAL SUMMARY"			   );
	    $display("====================================================");
	    $display("TOTAL TESTS : %0d",pass_cnt+fail_cnt		   );
	    $display("PASS        : %0d",pass_cnt			   );
	    $display("FAIL        : %0d",fail_cnt			   );
	    $display("====================================================");

	    #100;
	    $finish;
	end

	initial
	begin
	    $dumpfile("random_spi.vcd");
	    $dumpvars(0,tb_axi4_lite_top);
	end

	initial
	begin
	    #1000000;
	    $display("ERROR : Simulation Timeout");
	    $finish;
	end

endmodule




