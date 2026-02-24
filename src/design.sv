
`timescale 1ns/1ps
`default_nettype none

// ============================================================
// VSCPU MODULE
// ============================================================
module VSCPU (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] data_fromRAM,

    output reg         wrEn,
    output reg [13:0]  addr_toRAM,
    output reg [31:0]  data_toRAM
);

  localparam S_FETCH_ADDR     = 0;
  localparam S_FETCH_LATCH    = 1;
  localparam S_READ_A_ADDR    = 2;
  localparam S_READ_A_LATCH   = 3;
  localparam S_READ_B_ADDR    = 4;
  localparam S_READ_B_LATCH   = 5;
  localparam S_INDIRECT_ADDR  = 6;
  localparam S_INDIRECT_LATCH = 7;
  localparam S_EXEC           = 8;
  localparam S_HALT           = 15;

  reg [3:0]  st, stN;
  reg [13:0] PC, PCN;
  reg [31:0] IW, IWN;
  
  reg [31:0] R1, R1_next;
  reg [31:0] R2, R2_next;

  wire [3:0]  op = IW[31:28];
  wire [13:0] A  = IW[27:14];
  wire [13:0] B  = IW[13:0];
  wire [31:0] B_extended = {{18{B[13]}}, B};

  always @(posedge clk) begin
    if (rst) begin
      st <= S_FETCH_ADDR;
      PC <= 0;
      IW <= 0;
      R1 <= 0;
      R2 <= 0;
    end else begin
      st <= stN;
      PC <= PCN;
      IW <= IWN;
      R1 <= R1_next;
      R2 <= R2_next;
    end
  end

  always @* begin
    stN = st;
    PCN = PC;
    IWN = IW;
    R1_next = R1;
    R2_next = R2;

    wrEn = 0;
    addr_toRAM = 0; 
    data_toRAM = 0;

    case (st)
      S_FETCH_ADDR: begin
        addr_toRAM = PC;
        stN = S_FETCH_LATCH;
      end

      S_FETCH_LATCH: begin
        addr_toRAM = PC;
        IWN = data_fromRAM;
        stN = S_READ_A_ADDR;
      end

      S_READ_A_ADDR: begin
        addr_toRAM = A;
        stN = S_READ_A_LATCH;
      end

      S_READ_A_LATCH: begin
        addr_toRAM = A;
        R1_next = data_fromRAM;
        stN = S_READ_B_ADDR;
      end

      S_READ_B_ADDR: begin
        addr_toRAM = B;
        stN = S_READ_B_LATCH;
      end

      S_READ_B_LATCH: begin
        addr_toRAM = B;
        R2_next = data_fromRAM;

        if (op == 4'hA) 
            stN = S_INDIRECT_ADDR;
        else 
            stN = S_EXEC;
      end

      S_INDIRECT_ADDR: begin
        addr_toRAM = R2[13:0]; 
        stN = S_INDIRECT_LATCH;
      end

      S_INDIRECT_LATCH: begin
        addr_toRAM = R2[13:0];
        R2_next = data_fromRAM;
        stN = S_EXEC;
      end

      S_EXEC: begin
        PCN = PC + 1;

        case (op)
         4'h0: begin // ADD or SUB
    	wrEn = 1; 
    	addr_toRAM = A; 
    	if (IW[13]) 
        	data_toRAM = R1 + (~R2 + 1); 
    	else         
        	data_toRAM = R1 + R2;
		end

		4'h1: begin // ADDi or SUBi
    	wrEn = 1; 
    	addr_toRAM = A; 
    	if (IW[13]) 
        	data_toRAM = R1 + (~B_extended + 1); 
    	else         
        	data_toRAM = R1 + B_extended;
		end

          4'h2: begin //NAND
            wrEn=1; addr_toRAM=A; data_toRAM = ~(R1 & R2); 
          end 
          
          
          4'h3: begin //NANDi
            wrEn=1; addr_toRAM=A; data_toRAM = ~(R1 & B_extended); 
          end
          
          
          4'h4: begin //SRL
            wrEn=1; addr_toRAM=A; data_toRAM = R1 >> R2; 
          end
          
          
          4'h5: begin //SRLi
            wrEn=1; addr_toRAM=A; data_toRAM = R1 >> B; 
          end
          
          
          4'h6: begin //LT
            wrEn=1; addr_toRAM=A; data_toRAM = (R1 < R2) ? 1 : 0; 
          end 
          
          
          4'h7: begin  //LTi
            wrEn=1; addr_toRAM=A; data_toRAM = (R1 < B_extended) ? 1 : 0; 
          end
          
          
          4'h8: begin //CP
            wrEn=1; addr_toRAM=A; data_toRAM = R2; 
          end 
          
          
          4'h9: begin //CPi
            wrEn=1; addr_toRAM=A; data_toRAM = B_extended; 
          end 
          
          
          
          4'hA: begin  //CPI
            wrEn=1; addr_toRAM=A; data_toRAM = R2; 
          end
          
          
          4'hB: begin //CPIi
            wrEn=1; addr_toRAM=R1[13:0]; data_toRAM = R2; 
          end 
          
          
          4'hC: if (R2 == 0) PCN = R1[13:0]; //BZJ
          
          
          4'hD: if (R1 == 0) PCN = PC + B_extended;//BZJi
          
          
          4'hE: begin //MUL
            wrEn=1; addr_toRAM=A; data_toRAM = R1 * R2;
          end 
          
          
          4'hF: begin //MULi
            wrEn=1; addr_toRAM=A; data_toRAM = R1 * B_extended; 
          end 
          
        endcase

        stN = S_FETCH_ADDR;
      end

      S_HALT: begin
        stN = S_HALT;
      end
    endcase
  end
endmodule

// ============================================================
// Block RAM
// ============================================================
module blram(clk, rst, we, addr, din, dout);
  parameter SIZE = 14, DEPTH = 2**SIZE;
  input clk;
  input rst;
  input we;
  input [SIZE-1:0] addr;
  input [31:0] din;
  output reg [31:0] dout;
  reg [31:0] mem [0:DEPTH-1];

  always @(posedge clk) begin
    dout <= #1 mem[addr[SIZE-1:0]];
    if (we)
      mem[addr[SIZE-1:0]] <= #1 din;
  end
endmodule
