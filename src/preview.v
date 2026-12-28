module top #(parameter int DATA_W = 32)(
    input wire clk, rst_n,
    input wire start,
    output wire [DATA_W-1:0] mux_output,
    output wire vld_out
);
    localparam NUM_LANES = 3'd4;
    wire [7:0]  stream_char;
    wire [31:0] fanout_bus;
    wire [31:0] lane_results [NUM_LANES-1:0];

    dma_feeder u_dma(.clk, .rst_n, .stream_char, .stream_vld);
    predictor u_pred(.clk, .rst_n, .char_in(stream_char), .cipher_out, .vld_out);
    fanout u_fanout(.char_in(stream_char), .lane_chars(fanout_bus));
    simd_array #(NUM_LANES) u_simd(.clk, .rst_n, .lane_chars(fanout_bus), .bypass, .lane_results, .vld_out);
    mux #(NUM_LANES) u_mux(.clk, .lane_results, .sel, .out_data(mux_output), .vld_out);
    writeback u_wb(.clk, .rst_n, .in_data(mux_output), .leds, .uart_tx);
endmodule
