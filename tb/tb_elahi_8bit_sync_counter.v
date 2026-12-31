// Project   : elahi_8bit_sync_counter
// Testbench : Exhaustive 512/512 FSM transition self-checking RTL & Post-PnR GLS suite
`timescale 1ns/1ps
module tb_elahi_8bit_sync_counter;
    reg        clk = 0;
    reg        rst = 0;
    wire [7:0] count;
    reg  [7:0] exp = 8'd0;
    integer    cyc = 0;
    integer    err = 0;
    integer    s, k;
    integer    inc_trans = 0;
    integer    rst_trans = 0;

    elahi_8bit_sync_counter dut (.clk(clk), .rst(rst), .count(count));
`ifdef SDF_FILE
    initial $sdf_annotate(`SDF_FILE, dut);
`endif
    always #10 clk = ~clk;

    task step_check;
        input next_rst;
        begin
            @(negedge clk);
            rst = next_rst;
            @(posedge clk);
            #4;
            exp = next_rst ? 8'd0 : (exp + 8'd1);
            cyc = cyc + 1;
            if (^count === 1'bx || count !== exp) begin
                if (err < 20)
                    $display("FAIL cyc=%0d rst=%b exp=%0d got=%b", cyc, rst, exp, count);
                err = err + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/elahi_8bit_sync_counter.vcd");
        $dumpvars(0, tb_elahi_8bit_sync_counter);

        // 1. Power-on X-recovery check (single synchronous reset clears all 8 FFs)
        @(negedge clk);
        rst = 1'b1;
        @(posedge clk);
        #4;
        exp = 8'd0;
        cyc = 1;
        if (^count === 1'bx || count !== 8'd0) begin
            $display("FAIL X-recovery: got=%b", count);
            err = err + 1;
        end

        // 2. Synchronous reset glitch-immunity check (mid-cycle pulse must be ignored)
        step_check(1'b0); // count = 1
        step_check(1'b0); // count = 2
        #1; rst = 1'b1;
        #2; rst = 1'b0;
        #1;
        if (count !== 8'd2) begin
            $display("FAIL glitch-immunity: count=%b", count);
            err = err + 1;
        end

        // 3. Three full 256-state wraparounds (tests all 256 increment transitions 3x)
        step_check(1'b1);
        for (k = 0; k < 768; k = k + 1) begin
            step_check(1'b0);
            if (k < 256) inc_trans = inc_trans + 1;
            if (k == 260) $dumpoff; // keep VCD compact after first full wraparound
        end

        // 4. Exhaustive synchronous reset from every single state 0..255
        step_check(1'b1);
        for (s = 0; s < 256; s = s + 1) begin
            for (k = 0; k < s; k = k + 1) step_check(1'b0);
            step_check(1'b1);
            rst_trans = rst_trans + 1;
        end

        // 5. Alternating count/reset toggle stress
        for (k = 0; k < 20; k = k + 1) begin
            step_check(1'b0);
            step_check(1'b1);
        end

        if (err == 0)
            $display("ALL TESTS PASSED: %0d cycles, %0d/512 FSM transitions, X-recovery OK, glitch-immunity OK, 0 errors, 0 X/Z states",
                     cyc, inc_trans + rst_trans);
        else begin
            $display("FAILED: %0d errors", err);
            $fatal(1);
        end
        $finish;
    end
endmodule
