module fifo #(parameter DATA_WIDTH = 8, parameter DEPTH = 10 ) (
    input wire clk,
    input wire reset_ptr,
    input wire write_en,
    input wire read_en,
    input wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] read_data,
    output wire [DATA_WIDTH-1:0] write_data,
    output wire full,
    output wire empty,
    output wire [3:0] write_ptr_pos,
    output wire [3:0] read_ptr_pos
);

    reg [DATA_WIDTH-1:0] fifo_mem [0:DEPTH-1];
    reg [4:0] write_ptr;
    reg [4:0] read_ptr;
    reg [4:0] count;

    assign full = (count == DEPTH);
    assign empty = (count == 0);
    assign read_data = fifo_mem[read_ptr];
    assign write_data = (write_ptr == 0) ? fifo_mem[DEPTH-1] : fifo_mem[write_ptr-1];
    assign write_ptr_pos = (write_ptr == 4'hA) ? 4'bx : write_ptr[3:0];
    assign read_ptr_pos = (read_ptr == 4'hA) ? 4'bx : read_ptr[3:0];

    always @(posedge clk or posedge reset_ptr) begin
        if (reset_ptr) begin
            write_ptr <= 0;
            read_ptr <= 0;
            count <= 0;
        end else begin
            if (write_en && !full && read_en && !empty) begin
                // Simultaneous read and write
                fifo_mem[write_ptr] <= data_in;
                write_ptr <= (write_ptr + 1) % DEPTH;
                read_ptr <= (read_ptr + 1) % DEPTH;
            end else if (write_en && !full) begin
                // Write operation
                fifo_mem[write_ptr] <= data_in;
                write_ptr <= (write_ptr + 1) % DEPTH;
                count <= count + 1;
            end else if (read_en && !empty) begin
                // Read operation
                read_ptr <= (read_ptr + 1) % DEPTH;
                count <= count - 1;
            end
        end
    end

endmodule