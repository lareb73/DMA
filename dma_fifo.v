module dma_fifo #(
    parameter WIDTH = 32,
    parameter DEPTH = 8          
) (
    input  wire             clk,
    input  wire             rst,       
    input  wire             wr_en,
    input  wire [WIDTH-1:0] wr_data,
    output wire             full,
    input  wire             rd_en,
    output reg  [WIDTH-1:0] rd_data,
    output wire             empty,
    output reg  [$clog2(DEPTH):0] count,   
    output reg               overflow,      
    output reg               underflow      
);

    localparam PTR_W = $clog2(DEPTH);

    reg [WIDTH-1:0] mem [0:DEPTH-1];
    reg [PTR_W-1:0] wr_ptr;
    reg [PTR_W-1:0] rd_ptr;

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    wire do_write = wr_en && !full;
    wire do_read  = rd_en && !empty;

       always @(posedge clk or negedge rst) begin
        if (!rst) begin
            wr_ptr    <= {PTR_W{1'b0}};
            rd_ptr    <= {PTR_W{1'b0}};
            count     <= {(PTR_W+1){1'b0}};
            rd_data   <= {WIDTH{1'b0}};
            overflow  <= 1'b0;
            underflow <= 1'b0;
        end else begin
            overflow  <= 1'b0;
            underflow <= 1'b0;
 
            // write
            if (do_write) begin
                mem[wr_ptr] <= wr_data;
                wr_ptr      <= wr_ptr + 1'b1;
            end else if (wr_en && full) begin
                overflow <= 1'b1;   // write attempted while full, ignored
            end
 
            // read
            if (do_read) begin
                rd_data <= mem[rd_ptr];
                rd_ptr  <= rd_ptr + 1'b1;
            end else if (rd_en && empty) begin
                underflow <= 1'b1;  // read attempted while empty, ignored
            end
 
            // count update (handles simultaneous read+write)
            case ({do_write, do_read})
                2'b10:   count <= count + 1'b1;
                2'b01:   count <= count - 1'b1;
                default: count <= count;   // 00: no change, 11: write+read cancel out
            endcase
        end
    end
 
endmodule
 

