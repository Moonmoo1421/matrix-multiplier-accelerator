// ── Virtual wires connecting testbench to the DUT ──────────────
    logic        clk;
    logic        rst_n;
    logic        clr_accum;
    logic signed [7:0]  src_a;
    logic signed [7:0]  src_b;
    logic signed [23:0] mac_out;
  
  // ── Instantiate the Design Under Test (DUT) ────────────────────
    scalar_mac dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .clr_accum(clr_accum),
        .src_a    (src_a),
        .src_b    (src_b),
        .mac_out  (mac_out)
    );
  
// ── Clock generator: 10ns period = 100 MHz ─────────────────────
    initial clk = 0;
    always #5 clk = ~clk;
  
  // ── Golden reference model ──────────────────────────────────────
    longint signed golden;

    // ── Main stimulus ───────────────────────────────────────────────
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_scalar_mac);

        // Initialise all inputs to safe known values
        rst_n     = 0;
        clr_accum = 0;
        src_a     = 0;
        src_b     = 0;
        golden    = 0;

        // ── TEST 1: Hold in reset for 2 clock cycles ───────────────
        @(posedge clk); #1;
        @(posedge clk); #1;

        if (mac_out !== 24'sd0)
            $display("FAIL  reset check  | got=%0d expected=0", mac_out);
        else
            $display("PASS  reset check  | mac_out correctly 0 during reset");

        // Release reset
        rst_n = 1;

        // ── TEST 2: 1 x 1 = 1 ─────────────────────────────────────
        @(negedge clk);
        src_a = 8'sd1;  src_b = 8'sd1;
        golden = golden + (1 * 1);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  1 x 1        | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  1 x 1        | mac_out=%0d", mac_out);

        // ── TEST 3: Accumulate — 2 x 3 on top of previous ─────────
        @(negedge clk);
        src_a = 8'sd2;  src_b = 8'sd3;
        golden = golden + (2 * 3);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  accum 2x3    | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  accum 2x3    | mac_out=%0d (running total)", mac_out);

        // ── TEST 4: Negative x Positive ───────────────────────────
        @(negedge clk);
        src_a = -8'sd4;  src_b = 8'sd5;
        golden = golden + (-4 * 5);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  -4 x 5       | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  -4 x 5       | mac_out=%0d", mac_out);

        // ── TEST 5: Negative x Negative ───────────────────────────
        @(negedge clk);
        src_a = -8'sd8;  src_b = -8'sd8;
        golden = golden + (-8 * -8);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  -8 x -8      | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  -8 x -8      | mac_out=%0d", mac_out);

        // ── TEST 6: clr_accum wipes the total ─────────────────────
        @(negedge clk);
        clr_accum = 1;
        src_a = 8'sd10;  src_b = 8'sd10;
        golden = 0;
        @(posedge clk); #1;
        clr_accum = 0;

        if (mac_out !== 24'sd0)
            $display("FAIL  clr_accum    | got=%0d expected=0", mac_out);
        else
            $display("PASS  clr_accum    | accumulator correctly wiped to 0");

        // ── TEST 7: MAX positive x MAX positive ───────────────────
        @(negedge clk);
        src_a = 8'sd127;  src_b = 8'sd127;
        golden = golden + (127 * 127);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  127 x 127    | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  127 x 127    | mac_out=%0d", mac_out);

        // ── TEST 8: MAX negative x MAX positive ───────────────────
        @(negedge clk);
        src_a = -8'sd128;  src_b = 8'sd127;
        golden = golden + (-128 * 127);
        @(posedge clk); #1;

        if (mac_out !== golden[23:0])
            $display("FAIL  -128 x 127   | got=%0d expected=%0d", mac_out, golden[23:0]);
        else
            $display("PASS  -128 x 127   | mac_out=%0d", mac_out);
      
      // ── TEST 9: 16-element sequential dot-product (Stage 3 rehearsal) ──
        @(negedge clk);
        clr_accum = 1;
        @(posedge clk); #1;
        clr_accum = 0;
        golden = 0;

        begin
             logic signed [7:0] vec_a [0:15];
logic signed [7:0] vec_b [0:15];

vec_a[0]=5;   vec_a[1]=-3;  vec_a[2]=8;   vec_a[3]=-1;
vec_a[4]=2;   vec_a[5]=-7;  vec_a[6]=4;   vec_a[7]=6;
vec_a[8]=-9;  vec_a[9]=1;   vec_a[10]=3;  vec_a[11]=-2;
vec_a[12]=7;  vec_a[13]=-5; vec_a[14]=0;  vec_a[15]=9;

vec_b[0]=2;   vec_b[1]=4;   vec_b[2]=-1;  vec_b[3]=6;
vec_b[4]=-3;  vec_b[5]=5;   vec_b[6]=1;   vec_b[7]=-2;
vec_b[8]=3;   vec_b[9]=-4;  vec_b[10]=6;  vec_b[11]=7;
vec_b[12]=-1; vec_b[13]=2;  vec_b[14]=8;  vec_b[15]=-6;
          
            for (int i = 0; i < 16; i++) begin
                @(negedge clk);
                src_a = vec_a[i];
                src_b = vec_b[i];
                golden = golden + (longint'(vec_a[i]) * longint'(vec_b[i]));
                @(posedge clk); #1;

                if (mac_out !== golden[23:0])
                    $display("FAIL  dot_prod[%0d]  | a=%0d b=%0d got=%0d expected=%0d",
                              i, vec_a[i], vec_b[i], mac_out, golden[23:0]);
                else
                    $display("PASS  dot_prod[%0d]  | a=%0d b=%0d running_total=%0d",
                              i, vec_a[i], vec_b[i], mac_out);
            end
        end
      
      
      // ── TEST 10: 50 pseudo-random signed vectors ──────────────
        @(negedge clk);
        clr_accum = 1;
        @(posedge clk); #1;
        clr_accum = 0;
        golden = 0;

        begin
             logic signed [7:0] ra, rb;
            int fail_count_before = 0;

            for (int i = 0; i < 50; i++) begin
                ra = $random;
                rb = $random;

                @(negedge clk);
                src_a = ra;
                src_b = rb;
                golden = golden + (longint'(ra) * longint'(rb));
                @(posedge clk); #1;

                if (mac_out !== golden[23:0])
                    $display("FAIL  random[%0d]  | a=%0d b=%0d got=%0d expected=%0d",
                              i, ra, rb, mac_out, golden[23:0]);
                else
                    $display("PASS  random[%0d]  | a=%0d b=%0d running_total=%0d",
                              i, ra, rb, mac_out);
            end
        end
      

        // ── Final summary ──────────────────────────────────────────
        $display("─────────────────────────────────────────");
        $display("Simulation complete. Check PASS/FAIL above.");
        $display("─────────────────────────────────────────");
        $finish;
    end

    // ── Safety watchdog: kill simulation if it hangs ───────────────
    initial begin
        #10000;
        $display("WATCHDOG: simulation timed out");
        $finish;
    end

endmodule