module colour_to_hex (
    input [7:0] colour,
    output logic [2:0] hex
);

always_comb begin
    case (colour)
    8'h72 : hex = 0;
    8'h6F : hex = 1;
    8'h79 : hex = 2;
    8'h67 : hex = 3;
    8'h62 : hex = 4;
    8'h76 : hex = 5;
    default : hex = 3'b111;
    endcase
end
endmodule


module day_02 #(parameter int N = 8) (
    input [(N*8 - 1):0] mem,
    input clk,
    input reset,
    input in_valid, 
    output logic [31:0] value
);
logic [2:0] idx [N];
logic [2:0] result [N];
logic [6:0] total;
logic [2:0] prev_reg;

  generate
    for (genvar i = 0; i < N; i++) begin : color_idx
    colour_to_hex color1 (.colour(mem[i*8 +: 8]), .hex(idx[i]));
    end
  endgenerate

always_ff @(posedge clk) begin
    if (reset) begin
    value <= 0;
    prev_reg <= 0;
    end else begin
    if (in_valid) begin
    value <= value + total;
    prev_reg <= idx[N-1];
    end
    end
end

always_comb begin
    total = 0;

    if (idx[0] == 3'b111) begin
        result[0] = 0;
    end else if (idx[0] < prev_reg) 
        result[0] = 6 + (idx[0] - prev_reg);
    else if (idx[0] > prev_reg) 
        result[0] = idx[0] - prev_reg;
    else
        result[0] = 6;
    total = total + result[0];
    
    for (int i = 1; i < N; i++) begin
    if (idx[i] == 3'b111) begin
        result[i] = 0;
    end else if (idx[i-1] > idx[i]) 
        result[i] = 6 + (idx[i] - idx[i-1]);
    else if (idx[i-1] < idx[i]) 
        result[i] = idx[i] - idx[i-1];
    else
        result[i] = 6;

    total = total + result[i];
end
end
endmodule



        
        



