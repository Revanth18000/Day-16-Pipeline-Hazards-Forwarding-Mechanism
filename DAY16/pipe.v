module pipeline_forward_cpu (
    input clk,
    input reset,
    output reg [7:0] ACC
);

    // Program Counter
    reg [3:0] PC;

    // Instruction Memory
    reg [7:0] program [0:15];

    // Pipeline Registers
    reg [7:0] IF_IR;   // Fetch stage
    reg [7:0] EX_IR;   // Execute stage

    // Decode
    wire [3:0] EX_opcode  = EX_IR[7:4];
    wire [3:0] EX_operand = EX_IR[3:0];

    // Opcodes
    parameter ADD = 4'b0001;
    parameter SUB = 4'b0010;

    // ALU result register
    reg [7:0] alu_result;

    // Forwarding signal
    reg forward_enable;

    initial begin
        program[0] = 8'b0001_0001; // ADD 1
        program[1] = 8'b0010_0001; // SUB 1 (depends on previous)
        program[2] = 8'b0001_0010; // ADD 2
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            PC <= 0;
            ACC <= 0;
            IF_IR <= 0;
            EX_IR <= 0;
            alu_result <= 0;
        end else begin

            // -------- FETCH STAGE --------
            IF_IR <= program[PC];
            PC <= PC + 1;

            // -------- PIPELINE SHIFT --------
            EX_IR <= IF_IR;

            // -------- FORWARDING CHECK --------
            // If previous instruction updated ACC,
            // we forward ALU result instead of old ACC
            if (EX_opcode == ADD || EX_opcode == SUB)
                forward_enable <= 1;
            else
                forward_enable <= 0;

            // -------- EXECUTE STAGE --------
            if (forward_enable)
                alu_result <= ACC + EX_operand; // using latest ACC
            else
                alu_result <= ACC;

            // Apply operation
            case (EX_opcode)
                ADD: ACC <= ACC + EX_operand;
                SUB: ACC <= ACC - EX_operand;
            endcase

        end
    end

endmodule