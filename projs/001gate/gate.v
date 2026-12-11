module top (
  input  wire s1,
  input  wire s2,
  output wire led0
);
  assign led0 = ~(s1 & s2);
endmodule
