module tb_pipeline_forward;

    reg clk = 0;
    reg reset = 1;
    wire [7:0] ACC;

    // Instantiate CPU
    pipeline_forward_cpu DUT (
        .clk(clk),
        .reset(reset),
        .ACC(ACC)
    );

    // Clock generation (10 time units period)
    always #5 clk = ~clk;

    initial begin
        // Apply reset
        #10 reset = 0;

        // Let CPU run
        #90 $finish;
    end

endmodule