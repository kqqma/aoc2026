`timescale 1ns/1ps
module tb_day02;
  localparam int N = 8;
  localparam string FILENAME = "ex1.txt";

  //one signal for each port
  logic clk = 0;
  logic reset = 0;
  logic in_valid = 0;
  logic [(N*8 - 1):0] mem;
  logic [31:0] value;

  //create a DUT instance, day_02 is module name
  day_02 #(.N(N)) dut (.clk(clk), .reset(reset), .in_valid(in_valid), .mem(mem), .value(value));
 
  initial clk = 0; //set starting value
  always #5 clk = ~clk; // 100 MHz

  task automatic send_batch();
    in_valid = 1;
    @(posedge clk);
    @(negedge clk);
    in_valid = 0;
  endtask

  integer fd;
  integer c;
  int count;

initial begin
  in_valid = '0;
  reset = 1;
  count = 0;
  mem = '0;
  repeat (2) @(posedge clk); //wait for 2 clock cycles
  @(negedge clk);
  reset = 0;

  //open file
  fd = $fopen(FILENAME, "r");   // "r" = read
  if (fd == 0) $fatal(1, "couldn't open file");
c = $fgetc(fd);
  while (c != -1) begin
  if (c != "\n" && c != "\r") begin
    mem[count*8 +: 8] = c; //c is size 8 since each colour is an 8 bit hex
    count = count + 1; //increment count to go to next 8 bits in mem
    if (count == N) begin //mem is full now
      send_batch(); //pulse in_valid every full mem
      mem   = '0; //clear mem
      count = 0; //count from 0 again
    end
  end

  c = $fgetc(fd); //continue reading chars
end

if (count > 0) begin
  send_batch();
end

@(posedge clk);

    $display("N = %0d, file = %s, total = %0d", N, FILENAME, value);

    $fclose(fd);
    $finish;
  end

endmodule
