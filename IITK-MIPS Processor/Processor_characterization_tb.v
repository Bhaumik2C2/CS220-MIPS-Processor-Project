module processor_characterization_tb();

reg clock;
reg reset;
wire [31:0] a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11;

IITK_MIPS dut (clock,reset,a1,a2,a3,a4,a5,a6,a7,a8,a9,a10,a11);

always #5 clock = ~clock;

initial begin
  clock = 0;
  reset = 0;
  #1 reset = 1;

  // Freeze the current implementation's behavior. These expectations describe
  // the legacy design and are not assertions of standard MIPS ISA semantics.
  dut.Memory[0] = {6'd8, 5'd0, 5'd1, 16'hffff};          // addi immediate
  dut.Memory[1] = {6'd8, 5'd0, 5'd2, 16'h0001};          // addi r2,r0,1
  dut.Memory[2] = {6'd0, 5'd1, 5'd2, 5'd3, 5'd0, 6'd42}; // slt comparison
  dut.Memory[3] = {6'd8, 5'd0, 5'd4, 16'h0003};          // r4 = 3
  dut.Memory[4] = {6'd8, 5'd0, 5'd5, 16'h0002};          // r5 = 2
  dut.Memory[5] = {6'd0, 5'd0, 5'd4, 5'd5, 5'd2, 6'd0};  // sll encoding
  dut.Memory[6] = {6'd5, 5'd1, 5'd2, 16'hffff};          // backward bne

  #1 reset = 0;
  #68;

  if (dut.R[1] !== 32'h0000ffff ||
      dut.R[2] !== 32'd1 ||
      dut.R[3] !== 32'd0 ||
      dut.R[4] !== 32'd8 ||
      dut.R[5] !== 32'd2 ||
      dut.PC !== 32'h00040018)
  begin
    $display("FAIL: legacy execution changed: r1=%h r2=%h r3=%h r4=%h r5=%h PC=%h",
             dut.R[1], dut.R[2], dut.R[3], dut.R[4], dut.R[5], dut.PC);
    $fatal(1);
  end

  // The legacy reset block reacts to either reset transition and does not gate
  // clocked execution while reset remains high.
  dut.R[20] = 32'hdeadbeef;
  reset = 1;
  #1;
  if (dut.PC !== 32'd0 || dut.R[20] !== 32'd0)
  begin
    $display("FAIL: reset assertion no longer restores legacy state");
    $fatal(1);
  end

  dut.R[20] = 32'hdeadbeef;
  #9;
  if (dut.PC !== 32'd4 || dut.R[20] !== 32'hdeadbeef)
  begin
    $display("FAIL: clock behavior during asserted reset changed");
    $fatal(1);
  end

  reset = 0;
  #1;
  if (dut.PC !== 32'd0 || dut.R[20] !== 32'd0)
  begin
    $display("FAIL: reset deassertion behavior changed");
    $fatal(1);
  end

  $display("PASS: unchanged legacy processor behavior characterized");
  $finish;
end

endmodule
