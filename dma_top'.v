module dma_top (
input wire clk,
input wire rst,            
input wire start_transfer,
input wire [31:0] src_addr_init,
input wire [31:0] dst_addr_init,
input wire [31:0] length_init,
input wire bus_op_done,
input wire [31:0] read_data_buffer,
output wire [31:0] current_src_addr,
output wire [31:0] current_dst_addr,
output wire bus_read_req,
output wire bus_write_req,
output wire transfer_done,
output wire transfer_active,
output wire [31:0] write_data_out,
output wire fifo_full,
output wire fifo_empty);

dma_fsm u_fsm (
        .clk               (clk),
        .rst               (rst),
        .start_transfer    (start_transfer),
        .src_addr_init     (src_addr_init),
        .dst_addr_init     (dst_addr_init),
        .length_init       (length_init),
        .bus_op_done       (bus_op_done),
        .current_src_addr  (current_src_addr),
        .current_dst_addr  (current_dst_addr),
        .bus_read_req      (bus_read_req),
        .bus_write_req     (bus_write_req),
        .transfer_done     (transfer_done),
        .transfer_active   (transfer_active),
        .read_data_buffer  (read_data_buffer) );

    wire fifo_wr_en;
    wire fifo_rd_en;
    wire [31:0] fifo_rd_data;

    dma_fifo #(.WIDTH(32), .DEPTH(8)) u_fifo (
        .clk      (clk),
        .rst      (rst),
        .wr_en    (fifo_wr_en),
        .wr_data  (read_data_buffer),
        .full     (fifo_full),
        .rd_en    (fifo_rd_en),
        .rd_data  (fifo_rd_data),
        .empty    (fifo_empty),
        .count    (),
        .overflow (),
        .underflow()
    );

    reg read_pending;   
    always @(posedge clk or negedge rst) begin
        if (!rst)
            read_pending <= 1'b0;
        else if (bus_read_req)
            read_pending <= 1'b1;
        else if (bus_op_done && read_pending)
            read_pending <= 1'b0;
    end

    assign fifo_wr_en = read_pending && bus_op_done;   
    assign fifo_rd_en = bus_write_req;                 

    assign write_data_out = fifo_rd_data;

endmodule
