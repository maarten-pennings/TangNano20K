module top (
  input  wire s1,
  input  wire s2,
  output wire led0,
  output wire led1,
  output wire led4,
  output wire led5
);

//        +------------------ led0
//        |
//        |   +-----+
//   s1 --+---+     |   qn
//            | NOR O---+---- led4
//          +-+     |   |
//          | +-----+   |
//          |           |
//        +-------------+
//        | |
//        | +-----------+        
//        |             |
//        |   +-----+   |
//        +---+     |   |
//            | NOR O---+---- led5
//   s2 --+---+     |   q
//        |   +-----+
//        |
//        +------------------ led1
//
// Note: add --ignore-loops to nextpnr to bypass timing checks around the loop

  wire q;
  wire qn;
  
  assign qn= ~( s1 | q  );
  assign q = ~( qn | s2 );

  assign led0 = ~s1;
  assign led1 = ~s2;
  assign led4 = ~qn;
  assign led5 = ~q;
endmodule
