// There are issues in this source that I do not understand (hopefully "yet")

module top (
  input  wire s1,
  input  wire s2,
  output wire led0,
  output wire led1,
  output wire led4,
  output wire led5
);

//reg q = 0; // error (while converting FFs and LATCHes to types supported by the target) cannot be legalized: unsupported initial value and async reset value combination
  reg q = 1;

//For some reason the _first_ press on s2 does not reset q, nor light up led1 ... ??  
  always @(posedge s1, posedge s2) begin
    if( s1==1 ) begin 
      q <= 1; 
    end else begin
      q <= 0; 
    end
  end
  
  assign led0 = ~s1;
  assign led1 = ~s2;
  assign led4 = q;
  assign led5 = ~q;
endmodule


