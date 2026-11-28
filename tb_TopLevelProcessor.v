`timescale 1ns / 1ps

module tb_TopLevelProcessor;

    reg         clk;
    reg         rst;
    wire [15:0] led;

    // Fast simulation mode: bypass 1 MHz divider and shorten 1 s delay to 2 iterations
    TopLevelProcessor #(
        .SIM_BYPASS_CLK_DIV(1),
        .SIM_FAST_DELAY(1)
    ) uut (
        .clk(clk),
        .rst(rst),
        .led(led)
    );

    always #5 clk = ~clk;

    integer cycle;
    reg [31:0] min_sp;
    reg [31:0] sp_val;
    reg [15:0] prev_led;
    reg [15:0] expected_led [0:3];
    integer    stage_idx;
    integer    errors;

    initial begin
        expected_led[0] = 16'h1003; // Stage 1: LUI (LD12) + ORI (LD1,LD0 = 3)
        expected_led[1] = 16'h0001; // Stage 2: Signed BLT pass (LD0)
        expected_led[2] = 16'h0005; // Stage 3: Recursive fib(5) = 5 (LD2,LD0)
        expected_led[3] = 16'h0015; // Stage 4: ORI Done flag (LD4) + 5 (LD2,LD0)

        clk       = 1'b0;
        rst       = 1'b1;
        cycle     = 0;
        min_sp    = 32'hFFFF_FFFF;
        prev_led  = 16'h0000;
        stage_idx = 0;
        errors    = 0;

        repeat (2) @(posedge clk);
        rst = 1'b0;

        while (cycle < 1000 && uut.pc !== 32'h0000006C) begin
            @(posedge clk);
            #1;
            cycle = cycle + 1;

            sp_val = uut.m6.regs[2];
            if (sp_val != 32'd0 && sp_val < min_sp) begin
                min_sp = sp_val;
            end

            if (led !== prev_led) begin
                $display("[Cycle %0d] LED Stage %0d: 0x%04X -> 0x%04X", cycle, stage_idx + 1, prev_led, led);
                if (stage_idx < 4 && led !== expected_led[stage_idx]) begin
                    $display("FAIL: Expected LED stage %0d = 0x%04X, got 0x%04X!", stage_idx + 1, expected_led[stage_idx], led);
                    errors = errors + 1;
                end
                stage_idx = stage_idx + 1;
                prev_led  = led;
            end
        end

        @(posedge clk);
        #1;

        $display("============================================================");
        $display(" Task 2a / 2b Simulation Summary (completed in %0d cycles)", cycle);
        $display("============================================================");
        $display(" LED stages seen = %0d / 4    (0x1003 -> 0x0001 -> 0x0005 -> 0x0015)", stage_idx);
        $display(" Final LED       = 0x%04X     (expected 0x0015 steady)", led);
        $display(" x5  (t0)        = 0x%08X (expected 0x00001003) [LUI + ORI]", uut.m6.regs[5]);
        $display(" x20 (s4)        = %0d          (expected 1)          [Signed BLT]", uut.m6.regs[20]);
        $display(" x2  (sp) final  = 0x%08X (expected 0x00000200) [Stack restored]", uut.m6.regs[2]);
        $display(" x2  (sp) min    = 0x%08X (expected 0x000001D0) [4 stack frames]", min_sp);
        $display(" x18 (s2) fib(5) = %0d          (expected 5)          [Recursive fib]", uut.m6.regs[18]);
        $display(" x19 (s3) tagged = 0x%08X (expected 0x00000015) [ORI status]", uut.m6.regs[19]);
        $display("============================================================");

        if (stage_idx       !== 4)            begin $display("FAIL: Missing LED stages!"); errors = errors + 1; end
        if (led             !== 16'h0015)     begin $display("FAIL: Final LED != 0x0015!"); errors = errors + 1; end
        if (uut.m6.regs[5]  !== 32'h00001003) begin $display("FAIL: LUI+ORI mismatch!"); errors = errors + 1; end
        if (uut.m6.regs[20] !== 32'd1)        begin $display("FAIL: Signed BLT mismatch!"); errors = errors + 1; end
        if (uut.m6.regs[2]  !== 32'h00000200) begin $display("FAIL: Stack pointer not restored!"); errors = errors + 1; end
        if (min_sp          !== 32'h000001D0) begin $display("FAIL: Unexpected min_sp!"); errors = errors + 1; end
        if (uut.m6.regs[18] !== 32'd5)        begin $display("FAIL: fib(5) != 5!"); errors = errors + 1; end
        if (uut.m6.regs[19] !== 32'h00000015) begin $display("FAIL: ORI tagged result mismatch!"); errors = errors + 1; end

        if (errors == 0)
            $display("ALL TASK 2A/2B CHECKS PASSED!");
        else
            $display("TASK 2A/2B FAILED with %0d error(s).", errors);

        $finish;
    end

endmodule
