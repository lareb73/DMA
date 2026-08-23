// =============================================================================
// dma_fsm_tb.v - Testbench for dma_fsm.v
// =============================================================================
`timescale 1ns/1ps

module dma_fsm_tb;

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

    integer     bus_delay;

    // -------------------------------------------------------------------
    // DUT
    // -------------------------------------------------------------------
    dma_fsm dut (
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
        .read_data_buffer  (read_data_buffer)
    );

    // -------------------------------------------------------------------
    // Clock: 10ns period
    // -------------------------------------------------------------------
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // -------------------------------------------------------------------
    // Simple bus responder: whenever bus_read_req or bus_write_req is
    // seen, wait `bus_delay` cycles and pulse bus_op_done for one cycle.
    // -------------------------------------------------------------------
    initial bus_op_done = 1'b0;
    always @(posedge clk) begin
        if (bus_read_req || bus_write_req) begin
            repeat (bus_delay) @(posedge clk);
            bus_op_done <= 1'b1;
            read_data_buffer <= read_data_buffer + 32'h1111_1111;
            @(posedge clk);
            bus_op_done <= 1'b0;
        end
    end

    // -------------------------------------------------------------------
    // Waveform monitor
    // -------------------------------------------------------------------
    initial begin
        $display("time\tstate\tsrc_addr\tdst_addr\trd_req\twr_req\tactive\tdone");
        forever begin
            @(posedge clk);
            $display("%4t\t%0d\t%h\t%h\t%b\t%b\t%b\t%b",
                      $time, dut.state, current_src_addr, current_dst_addr,
                      bus_read_req, bus_write_req, transfer_active, transfer_done);
        end
    end

    // -------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------
    initial begin
        // Init
        rst              = 1'b0;   // assert reset (active-low)
        start_transfer   = 1'b0;
        src_addr_init    = 32'h0000_0000;
        dst_addr_init    = 32'h0000_0000;
        length_init      = 32'd0;
        read_data_buffer = 32'h0000_0000;
        bus_delay        = 2;

        repeat (3) @(posedge clk);
        rst = 1'b1;                // release reset
        repeat (2) @(posedge clk);

        // ---------------- Test 1: single-word transfer ----------------
        src_addr_init  = 32'h1000_0000;
        dst_addr_init  = 32'h2000_0000;
        length_init    = 32'd1;
        start_transfer = 1'b1;
        @(posedge clk);
        start_transfer = 1'b0;

        wait (transfer_done == 1'b1);
        @(posedge clk);
        if (current_src_addr !== 32'h1000_0000 || current_dst_addr !== 32'h2000_0000)
            $display("FAIL Test1: addresses moved unexpectedly for length=1 (src=%h dst=%h)",
                      current_src_addr, current_dst_addr);
        else
            $display("PASS Test1: single-word transfer completed, addresses held at start values");

        repeat (3) @(posedge clk);

        // ---------------- Test 2: multi-word (4-word) transfer --------
        src_addr_init  = 32'h3000_0000;
        dst_addr_init  = 32'h4000_0000;
        length_init    = 32'd4;
        start_transfer = 1'b1;
        @(posedge clk);
        start_transfer = 1'b0;

        wait (transfer_done == 1'b1);
        @(posedge clk);
        if (current_src_addr !== (32'h3000_0000 + 3*4) ||
            current_dst_addr !== (32'h4000_0000 + 3*4))
            $display("FAIL Test2: expected addresses to advance by 3 words, got src=%h dst=%h",
                      current_src_addr, current_dst_addr);
        else
            $display("PASS Test2: 4-word burst completed, addresses advanced correctly");

        repeat (3) @(posedge clk);

        // ---------------- Test 3: reset mid-transfer -------------------
        src_addr_init  = 32'h5000_0000;
        dst_addr_init  = 32'h6000_0000;
        length_init    = 32'd8;
        start_transfer = 1'b1;
        @(posedge clk);
        start_transfer = 1'b0;

        repeat (5) @(posedge clk);   // interrupt mid-transfer
        rst = 1'b0;
        repeat (2) @(posedge clk);
        rst = 1'b1;
        repeat (2) @(posedge clk);
        if (dut.state !== 3'b000)
            $display("FAIL Test3: FSM did not return to IDLE after reset (state=%0d)", dut.state);
        else
            $display("PASS Test3: async reset returns FSM to IDLE");

        repeat (3) @(posedge clk);
        $display("Testbench complete.");
        $finish;
    end

endmodule
