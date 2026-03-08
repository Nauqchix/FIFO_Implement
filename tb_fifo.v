`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/20/2024 03:30:33 PM
// Design Name: 
// Module Name: 
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module tb_fifo();

    // Parameters
    parameter DATA_WIDTH = 8;
    parameter DEPTH = 10;
    
    // Signals
    reg clk;
    reg reset_ptr;
    reg write_en;
    reg read_en;
    reg [DATA_WIDTH-1:0] data_in;
    wire [DATA_WIDTH-1:0] write_data;
    wire [DATA_WIDTH-1:0] read_data;
    wire [3:0] write_ptr_pos;
    wire [3:0] read_ptr_pos;
    wire full;
    wire empty;

    // DUT instantiation
    fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) uut (
        .clk(clk),
        .reset_ptr(reset_ptr),
        .write_en(write_en),
        .read_en(read_en),
        .data_in(data_in),
        .write_data(write_data),
        .read_data(read_data),
        .full(full),
        .empty(empty),
        .write_ptr_pos(write_ptr_pos),
        .read_ptr_pos(read_ptr_pos)
    );

    // Clock generation
    always #5 clk = ~clk; // 10ns period, 100MHz clock

    initial begin
        // Initialize signals
        clk = 0;
        reset_ptr = 0;
        write_en = 0;
        read_en = 0;
        data_in = 0;

        #10 reset_ptr = 1;
        #10 reset_ptr = 0;

        // Write first
        write_en = 1;
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            data_in = i;
            #10; // wait for one clock cycle
        end
        write_en = 0;

        // Read later
        read_en = 1;
        #10; 
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            #10; // wait for one clock cycle
        end
        read_en = 0;
        
        
        
        // Simultaneous read and write
        write_en = 1;
        read_en = 1;
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            data_in = i;
            #10; // wait for one clock cycle
        end
        write_en = 0;
        read_en = 0;
        
        #10 reset_ptr = 0;
        #10 reset_ptr = 0;
        
        // dont write dont read
        write_en = 0;
        read_en = 0;
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            data_in = i;
            #10; // wait for one clock cycle
        end
        
        #10 reset_ptr = 0;
        #10 reset_ptr = 0;
        
        // read first 
        read_en = 1;
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            #10; // wait for one clock cycle
        end
        read_en = 0;
        
        // write later
        write_en = 1;
        #10;
        for (integer i = 0; i < DEPTH; i = i + 1) begin
            data_in = i;
            #10; // wait for one clock cycle
        end
         write_en = 0;
// Finish simulation
        #20;
        $stop;
    end

endmodule