
`timescale 1ns/1ps

module dma_top_tb;

    reg         clk;
    reg         rst;                 // active-low async reset
    reg         start_transfer;
    reg  [31:0] src_addr_init;
    reg  [31:0] dst_addr_init;
    reg  [31:0] length_init;
    reg         bus_op_done;
    reg  [31:0] read_data_buffer;

    wire [31:0] current_src_addr;
    wire [31:0] current_dst_addr;
    wire        bus_read_req;
    wire        bus_write_req;
    wire        transfer_done;
    wire        transfer_active;
    wire [31:0] write_data_out;
    wire        fifo_full;
    wire        fifo_empty;

    integer     i;
    integer     errors;
    reg  [31:0] expected_data;

    // -------------------------------------------------------------------
    // DUT
    // -------------------------------------------------------------------
    dma_top dut (
        .clk               (clk),
        .rst               (rst),
        .start_transfer    (start_transfer),
        .src_addr_init     (src_addr_init),
        .dst_addr_init     (dst_addr_init),
        .length_init       (length_init),
        .bus_op_done       (bus_op_done),
        .read_data_buffer  (read_data_buffer),
        .current_src_addr  (current_src_addr),
        .current_dst_addr  (current_dst_addr),
        .bus_read_req      (bus_read_req),
        .bus_write_req     (bus_write_req),
        .transfer_done     (transfer_done),
        .transfer_active   (transfer_active),
        .write_data_out    (write_data_out),
        .fifo_full         (fifo_full),
        .fifo_empty        (fifo_empty)
    );

    // -------------------------------------------------------------------
    // Clock: 10ns period
    // -------------------------------------------------------------------
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // -------------------------------------------------------------------
    // Task: run one read/write beat and check the FIFO-fed write data
    //   - drive bus_op_done for the read once bus_read_req is seen
    //   - drive bus_op_done for the write once bus_write_req is seen
    //   - check write_data_out equals the word that was read
    // -------------------------------------------------------------------
    task do_beat(input [31:0] read_val);
        begin
            // respond to the read request
            wait (bus_read_req == 1'b1);
            @(posedge clk);
            read_data_buffer = read_val;
            bus_op_done = 1'b1;
            @(posedge clk);
            bus_op_done = 1'b0;

            // respond to the write request
            wait (bus_write_req == 1'b1);
            @(posedge clk);
            bus_op_done = 1'b1;
            @(posedge clk);
            bus_op_done = 1'b0;

            if (write_data_out !== read_val) begin
                $display("FAIL: beat expected write_data_out=%h, got %h", read_val, write_data_out);
                errors = errors + 1;
            end else begin
                $display("PASS: beat write_data_out=%h correct", write_data_out);
            end
        end
    endtask

    // -------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------
    initial begin
        rst              = 1'b0;   // assert reset
        start_transfer   = 1'b0;
        src_addr_init    = 32'd0;
        dst_addr_init    = 32'd0;
        length_init      = 32'd0;
        bus_op_done      = 1'b0;
        read_data_buffer = 32'd0;
        errors           = 0;

        repeat (3) @(posedge clk);
        rst = 1'b1;                // release reset
        repeat (2) @(posedge clk);

        if (fifo_empty !== 1'b1) begin
            $display("FAIL: FIFO not empty after reset");
            errors = errors + 1;
        end

        // ---------------- Test 1: single-word transfer ----------------
        src_addr_init  = 32'h1000_0000;
        dst_addr_init  = 32'h2000_0000;
        length_init    = 32'd1;
        start_transfer = 1'b1;
        @(posedge clk);
        start_transfer = 1'b0;

        do_beat(32'hAAAA_0001);

        wait (transfer_done == 1'b1);
        @(posedge clk);
        $display("Test1 done: fifo_empty=%b", fifo_empty);

        repeat (3) @(posedge clk);

        // ---------------- Test 2: 4-word burst, checked word by word --
        src_addr_init  = 32'h3000_0000;
        dst_addr_init  = 32'h4000_0000;
        length_init    = 32'd4;
        start_transfer = 1'b1;
        @(posedge clk);
        start_transfer = 1'b0;

        for (i = 0; i < 4; i = i + 1)
            do_beat(32'hBBBB_0000 + i);

        wait (transfer_done == 1'b1);
        @(posedge clk);
        $display("Test2 done: fifo_empty=%b (expect 1)", fifo_empty);
        if (fifo_empty !== 1'b1) begin
            $display("FAIL: FIFO should be empty once all 4 words have been popped");
            errors = errors + 1;
        end

        repeat (3) @(posedge clk);

        // ---------------- Summary --------------------------------------
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
