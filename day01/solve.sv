module common_id (
    input [9:0] data,
    input clk,
    input reset,
    input in_valid,
    input in_last,
    output [32:0] commonid,
    output [32:0] commonidlow,
    output done
);
logic [15:0] mem [0:1023];
typedef enum logic [1:0] {COUNT, SCAN, DONE} state_t;
state_t state;
logic [9:0] addr;
logic [9:0] top1, top2, top3;
logic [9:0] bot1, bot2, bot3;

logic [15:0] bot1_cnt, bot2_cnt, bot3_cnt;
always_ff @(posedge clk) begin
    if (reset) begin
        state <= COUNT;
        addr  <= 0;
        top1  <= 0; top2 <= 0; top3 <= 0;
        bot1  <= 0; bot2 <= 0; bot3 <= 0;
        bot1_cnt <= 16'hFFFF; bot2_cnt <= 16'hFFFF; bot3_cnt <= 16'hFFFF;
        for (int i = 0; i < 1024; i++) mem[i] <= 0;
    end else begin
        case (state)
            COUNT: begin
                if (in_valid)
                    mem[data] <= mem[data] + 1;
                if (in_last)
                    state <= SCAN;
            end

            SCAN: begin
                if (mem[addr] > mem[top1]) begin
                top1 <= addr;
                top2 <= top1;
                top3 <= top2;
                end else if (mem[addr] > mem[top2]) begin
                top2 <= addr;
                top3 <= top2;
                end else if (mem[addr] > mem[top3]) begin
                top3 <= addr;
                end
                if (mem[addr] != 0) begin
                if (mem[addr] < bot1_cnt) begin
                bot1 <= addr;
                bot2 <= bot1;
                bot3 <= bot2;

                bot1_cnt <= mem[addr];
                bot2_cnt <= bot1_cnt;
                bot3_cnt <= bot2_cnt;
                end else if (mem[addr] < bot2_cnt) begin
                bot2 <= addr;
                bot3 <= bot2;

                bot2_cnt <= mem[addr];
                bot3_cnt <= bot2_cnt;
                end else if (mem[addr] < bot3_cnt) begin
                bot3 <= addr;

                bot3_cnt <= mem[addr];
                end
                end
                addr <= addr + 1;
                if (addr == 999)
                    state <= DONE;
                end

            DONE: ;
        endcase
    end
end

assign done     = (state == DONE);
assign commonid = top1 * top2 * top3;
assign commonidlow = bot1 * bot2 * bot3;
endmodule