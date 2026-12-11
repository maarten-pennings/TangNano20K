module top (
  input  wire s1,
  input  wire s2,
  output wire led0,
  output wire led1,
  output wire led4,
  output wire led5
);
  assign led0 = ~s1;
  assign led1 = ~s2;
  assign led4 = ~(s1 & s2);
  assign led5 = ~(s1 | s2);
endmodule
