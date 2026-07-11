// ============================================================
// Module  : scalar_mac
// Purpose : 8-bit signed Multiply-Accumulate Unit
// Inputs  : clk, rst_n, clr_accum, src_a [7:0], src_b [7:0]
// Output  : mac_out [23:0]
// ============================================================

module scalar_mac (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clr_accum,
    input  wire signed [7:0]  src_a,
    input  wire signed [7:0]  src_b,
    output wire signed [23:0] mac_out
);

// ── Internal signal declarations ──────────────────────────────
    wire signed [15:0] product;      // Step 1: raw 8x8 multiply result
    wire signed [23:0] product_ext;  // Step 2: product sign-extended to 24 bits
    wire signed [23:0] accum_next;   // Step 3: adder output (next value of accumulator)
    reg  signed [23:0] accum_reg;    // Step 4: the accumulator flip-flop register
  
  // ── Thing 2: Multiplier ────────────────────────────────────────
    assign product = src_a * src_b;
  
  // ── Thing 3: Sign-extension 16→24 bits ────────────────────────
    assign product_ext = { {8{product[15]}}, product };
  
  // ── Thing 4: Accumulator register ─────────────────────────────
    always @(posedge clk) begin
        if (!rst_n)
            accum_reg <= 24'sd0;
        else if (clr_accum)
            accum_reg <= 24'sd0;
        else
            accum_reg <= accum_next;
    end

    // ── Output assignment ──────────────────────────────────────────
    assign accum_next = accum_reg + product_ext;
    assign mac_out    = accum_reg;

endmodule
