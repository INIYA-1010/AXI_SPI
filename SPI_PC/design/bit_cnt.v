module bit_counter #(
    parameter DATA_WIDTH = 8
)(
    input  wire clk,
    input  wire rst_n,
    input  wire clear,
    input  wire count_enable,
    output wire bit_done
);

    reg [4:0] bit_count;

    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
            bit_count <= 5'd0;
        else if (clear)
            bit_count <= 5'd0;
        else if (count_enable && !bit_done)
            bit_count <= bit_count + 1'b1;
    end

    assign bit_done = (bit_count == DATA_WIDTH);

endmodule
