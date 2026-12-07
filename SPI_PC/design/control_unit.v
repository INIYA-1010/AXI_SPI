module control_unit (
	input clk,
	input rst_n,
	input start,
	input bit_done,
	input clear,
	output reg cs_n,
	output reg clk_gen_enable,
	output reg shift_reg_load,
	output reg transfer_done
	);

	parameter [1:0] IDLE     = 2'b00;
	parameter [1:0] TRANSFER = 2'b01;
	parameter [1:0] DONE     = 2'b10;
	reg [1:0] current_state;
	reg [1:0] next_state;

always @(posedge clk or negedge rst_n)
	begin
        if (!rst_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

always @(*) begin
        case (current_state)
            IDLE: begin
                if (start)
                    next_state = TRANSFER;
                else
                    next_state = IDLE;
            end

            TRANSFER: begin
                if (!clear && bit_done)
                    next_state = DONE;
                else
                    next_state = TRANSFER;
            end

            DONE: begin
                next_state = IDLE;
            end
            default: begin
                next_state = IDLE;
            end
	endcase
        end

always @(posedge clk or negedge rst_n)
	begin
        if (!rst_n)
		begin
		cs_n <= 1'b1;
		clk_gen_enable <= 1'b0;
		shift_reg_load <= 1'b0;
		transfer_done <= 1'b0;
		end
	else
		begin
		cs_n <= 1'b1;
		clk_gen_enable <= 1'b0;
		shift_reg_load <= 1'b0;
		transfer_done <= 1'b0;
	case (next_state)
                IDLE: begin
                    cs_n <= 1'b1;
                end

                TRANSFER: begin
                    cs_n           <= 1'b0;
                    clk_gen_enable <= 1'b1;
                    if (current_state == IDLE)
                        shift_reg_load <= 1'b1;
                end

                DONE: begin
                    cs_n          <= 1'b0;
                    transfer_done <= 1'b1;
                end
	endcase
      end
    end

endmodule
