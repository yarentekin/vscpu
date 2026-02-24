
module tb_VSCPU;
  parameter SIZE = 14, DEPTH = 2**SIZE;

  reg clk, rst;
  wire wrEn;
  wire [13:0] addr_toRAM;
  wire [31:0] data_toRAM, data_fromRAM;

  VSCPU cpu (
    .clk(clk),
    .rst(rst),
    .data_fromRAM(data_fromRAM),
    .wrEn(wrEn),
    .addr_toRAM(addr_toRAM),
    .data_toRAM(data_toRAM)
  );

  reg [31:0] mem [0:DEPTH-1];
  wire [31:0] view_mem_100 = mem[100]; 
  wire [31:0] view_mem_101 = mem[101]; 
  wire [31:0] view_mem_102 = mem[102]; 
  wire [31:0] view_mem_104 = mem[104]; 
  wire [31:0] view_mem_105 = mem[105]; 
  wire [31:0] view_mem_108 = mem[108]; 
  wire [31:0] view_mem_110 = mem[110]; 
  wire [31:0] view_mem_111 = mem[111]; 
  wire [31:0] view_mem_112 = mem[112];
  wire [31:0] view_mem_113 = mem[113];
  wire [31:0] view_mem_114 = mem[114]; 
  wire [31:0] view_mem_120 = mem[120]; 
  wire [31:0] view_mem_121 = mem[121]; 
  
  assign data_fromRAM = mem[addr_toRAM];
  
  always @(posedge clk) begin
    if (wrEn) begin
      mem[addr_toRAM] <= data_toRAM;
    end
  end

  initial clk = 0;
  always #5 clk = ~clk;

  integer i;
  initial begin
    $dumpfile("cpu_final.vcd");
    $dumpvars(0, tb_VSCPU);

    for (i = 0; i < DEPTH; i = i + 1) mem[i] = 0;

    mem[0]  = 32'h901b8003;
    mem[1]  = 32'h190065;
    mem[2]  = 32'he0190066;
    mem[3]  = 32'h50198001;
    mem[4]  = 32'h801a0064;
    mem[5]  = 32'h101a0005;
    mem[6]  = 32'h201a006c;
    mem[7]  = 32'h301a0005;
    mem[8]  = 32'h401b0066;
    mem[9]  = 32'hf01b0003;
    mem[10] = 32'h1b8067;
    mem[11] = 32'h801c006e;
    mem[12] = 32'h601c006f;
    mem[13] = 32'hc01bc070;
    mem[14] = 32'hd019400b;
    mem[19] = 32'hf0194003;
    mem[20] = 32'h801a4066;
    mem[21] = 32'h701a4002;
    mem[22] = 32'hc01c4069;
    mem[35] = 32'hd01bc035;
    mem[54] = 32'hb01c806f;
    mem[55] = 32'ha01e4066;

    mem[100] = 32'h5;
    mem[101] = 32'h8;
    mem[102] = 32'h10;
    mem[103] = 32'hffffffff;
    mem[108] = 32'h10007;
    mem[111] = 32'h1;
    mem[113] = 32'h23;
    mem[114] = 32'h78;

    rst = 1;
    #10 rst = 0;
    
    #5000; 

    $display("\n=== FINAL MEM CHECKS ===");
    $display("mem[100]=%0d (Expected: 6944)", mem[100]);
    $display("mem[101]=%0d (Expected: 24)", mem[101]);
    $display("mem[102]=%0d (Expected: 2)", mem[102]);
    $display("mem[104]=%0d (Expected: 4294967290)", mem[104]);
    $display("mem[105]=%0d (Expected: 0)", mem[105]);
    $display("mem[108]=%0d (Expected: 108)", mem[108]);
    $display("mem[110]=%0d (Expected: 0)", mem[110]);
    $display("mem[112]=%0d (Expected: 1)", mem[112]);
    $display("mem[120]=%0d (Expected: 1)", mem[120]);
    $display("mem[121]=%0d (Expected: 3759734886)", mem[121]);
    
    $finish;
  end
endmodule
