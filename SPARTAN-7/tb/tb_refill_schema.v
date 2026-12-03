`timescale 1ns / 1ps


module tb_refill_schema;

    reg clk, rstn;
    
    reg valid_rx;
    reg [7:0] rx;
    
    localparam [31:0] INST_0 = 32'd1;
    localparam [31:0] INST_1 = 32'd2;
    localparam [31:0] INST_2 = 32'd3;
    localparam [31:0] INST_3 = 32'd4;
    
    localparam [3:0] UPCODE_REFILL = {4{1'b1}};
    localparam [27:0] REFILL_UPCODE_ADDITIONAL = {28{1'b0}};
    localparam [31:0] INST_REFILL = {UPCODE_REFILL, REFILL_UPCODE_ADDITIONAL};
    
    task inserting_whole_inst;
        input [2:0] opt;
        reg [31:0] instruction_reg;
        
        integer i;
        begin
            case (opt)
                3'd0: begin
                    instruction_reg = INST_0;
                end
                3'd2: begin
                    instruction_reg = INST_1;
                end
                3'd3: begin
                    instruction_reg = INST_2;
                end
                3'd4: begin
                    instruction_reg = INST_3;
                end
                3'd5: begin
                    instruction_reg = INST_REFILL;
                end
                default: ;
            endcase
        
            for (i = 0; i < 4; i = i + 1) begin
                @(negedge clk)
                valid_rx = 1'b1;
                rx = instruction_reg[(3 - i)*8 +: 8];
            end
            
            @(negedge clk)
            valid_rx = 1'b0;
        end
    endtask
    
    
    localparam integer BURST_NUM = 4;
    localparam integer INSTRUCTION_ADDR_WIDTH = 6;
    localparam integer INSTRUCTION_WIDTH = 32;
    
    wire burst_valid_instruction;
    wire [INSTRUCTION_WIDTH-1:0] burst_instruction;
    
    spi_burst #( .BURST_NUM(BURST_NUM) ) uut_inst_burst (
        .clk(clk),
        .rstn(rstn),
        
        .rx_valid(valid_rx),
        .rx_data(rx),
        
        .valid(burst_valid_instruction),
        .burst(burst_instruction)
    );
    
    wire filler_valid_inst;
    wire [INSTRUCTION_WIDTH-1:0] filler_inst;
    wire [(1 << INSTRUCTION_ADDR_WIDTH)-1:0] addr_instr;
    wire [1:0] filler_state;
    reg p_start_rerill;
    intsruction_filler #(
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH),
        .BURST_NUM(BURST_NUM)
    ) uut_host_ints (
        .clk(clk),
        .rstn(rstn),
        
        .p_start(p_start_rerill),
        .burst_valid_instruction(burst_valid_instruction),
        .burst_instruction(burst_instruction),
        
        .valid_inst(filler_valid_inst),
        .addr_instr(addr_instr),
        .inst(filler_inst),
        .state(filler_state)
    );
    
    
    wire fetch_enable;
    wire fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] fetch_pc;
    fetch #(
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_fetch (
        .clk(clk),
        .rstn(rstn),
        
        .clear(p_start_rerill),
        
        .enable(fetch_enable),
        
        .valid_pc(fetch_valid_pc),
        .pc(fetch_pc)
    );
    
    
    wire rom_enable = fetch_valid_pc;
    wire [INSTRUCTION_ADDR_WIDTH-1:0] rom_inst_addr = fetch_pc;
    
    wire rom_valid_instruction;
    wire [INSTRUCTION_WIDTH-1:0] rom_instruction;
    
    program_rom #(
        .INSTRUCTION_WIDTH(INSTRUCTION_WIDTH),
        .INSTRUCTION_ADDR_WIDTH(INSTRUCTION_ADDR_WIDTH)
    ) uut_rom (
        .clk(clk),
        .rstn(rstn),
        
        .p_flip(p_start_rerill),
        
        .filler_valid_inst(filler_valid_inst),
        .filler_addr_instr(addr_instr),
        .filler_inst(filler_inst),
        
        .fetch_valid_pc(rom_enable),
        .fetch_pc(rom_inst_addr),
        
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction)
    );
    
    wire valid_refill;
    upcode uut_upcode (
        .valid_instruction(rom_valid_instruction),
        .instruction(rom_instruction),
        
        .valid_refill(valid_refill)
    );
    
//    instruction_controller uut_instruction_ctrl (
//        .clk(clk),
//        .rstn(rstn),
        
//        .valid_refill(valid_refill),
//        .fetch_enable(fetch_enable),
        
//        .filler_state(filler_state),
        
//        .p_refill(p_start_rerill)
//    );
    
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        rstn = 0; 
        valid_rx = 0;
        rx = 0;
        p_start_rerill = 0;
        #10
        
        rstn = 1; #10
        
        p_start_rerill = 1; #10
        
        p_start_rerill = 0; #10
        
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        inserting_whole_inst(3'd0); inserting_whole_inst(3'd1); inserting_whole_inst(3'd2); inserting_whole_inst(3'd3); inserting_whole_inst(3'd4);
        
        #100
        
        $finish;
    
    end

endmodule
