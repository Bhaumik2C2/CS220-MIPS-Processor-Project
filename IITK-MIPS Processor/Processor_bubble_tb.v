module processor_bubble_tb();

reg clock;
reg reset;
wire [31:0] a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11;

IITK_MIPS dut (clock,reset,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11);

always #5 clock = ~clock;

initial begin
  clock = 0;
  reset = 0;
  #1 reset = 1;
  #6 reset = 0;

  #19000;
  if (a1 !== 32'd1 || a2 !== 32'd2 || a3 !== 32'd3 ||
      a4 !== 32'd4 || a5 !== 32'd5 || a6 !== 32'd6 ||
      a7 !== 32'd7 || a8 !== 32'd8 || a9 !== 32'd9 ||
      a10 !== 32'd10 || a11 !== 32'd10)
  begin
    $display("FAIL: bubble sort result = %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d (size %0d)",
             a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11);
    $fatal(1);
  end

  $display("PASS: unchanged processor sorts 1 2 3 4 5 6 7 8 9 10");
  $finish;
end

endmodule
