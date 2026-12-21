// SDRAM 颗粒仿真行为模型 (位扩展 32bit DQ + 字扩展 2 rank)。
// 与 ysyxSoC 的 sdram_axi_core 通过 SDRAM 引脚通信。
// 约定: clk = ~clk_i; 命令在 clk 上升沿采样; cke=1 且 cs=0 时命令有效。
//   命令 {cs,ras,cas,we}: NOP=0111 ACTIVE=0011 READ=0101 WRITE=0100
//                         PRECHARGE=0010 REFRESH=0001 MRS=0000
//   位扩展后: READ 单拍输出 32bit; WRITE 单拍采样 32bit; dqm 4 位逐字节屏蔽。
//   字扩展: rank (1 位片选) 选择两组"位扩展内存", 两组共用命令/地址/数据总线,
//           仅被选中的 rank 驱动/接收数据, 等价于两条内存条的片选。
module sdram (
  input         clk,
  input         cke,
  input         cs,
  input         ras,
  input         cas,
  input         we,
  input  [12:0] a,
  input  [ 1:0] ba,
  input  [ 3:0] dqm,
  input         rank,
  inout  [31:0] dq
);

  reg [31:0] mem [0:33554431];   // {rank, ba, row, col} = 2 * 4 * 8192 * 512 = 2^25
  reg [12:0] row [0:7];          // 每 (rank, bank) 一个已激活行
  reg [1:0]  rd_beat;            // 0=空闲, 1/2 为延迟拍
  reg [31:0] rd_d0;
  reg        rd_rank;

  localparam NOP=4'b0111, ACTIVE=4'b0011, READ=4'b0101, WRITE=4'b0100,
             PRECHARGE=4'b0010, REFRESH=4'b0001, MRS=4'b0000;

  wire [3:0]  cmd = {cs, ras, cas, we};
  wire [8:0]  col = a[8:0];
  wire [2:0]  rb  = {rank, ba};       // rank+bank 行缓冲索引
  wire [24:0] a0  = {rank, ba, row[rb], col};

  assign dq = (rd_beat == 2'd1 && rd_rank == rank) ? rd_d0 : 32'bz;

  integer i;
  initial begin
    for (i = 0; i < 8; i = i + 1) row[i] = 13'd0;
    rd_beat = 2'd0;
    rd_rank = 1'b0;
  end

  always @(posedge clk) begin
    if (cke && !cs) begin
      case (cmd)
        ACTIVE: row[rb] <= a;
        READ: begin
          rd_d0   <= mem[a0];
          rd_rank <= rank;
          rd_beat <= 2'd1;
        end
        WRITE: begin
          if (!dqm[0]) mem[a0][7:0]   <= dq[7:0];
          if (!dqm[1]) mem[a0][15:8]  <= dq[15:8];
          if (!dqm[2]) mem[a0][23:16] <= dq[23:16];
          if (!dqm[3]) mem[a0][31:24] <= dq[31:24];
        end
        default: ;
      endcase
    end
    if (rd_beat == 2'd1)      rd_beat <= 2'd2;
    else if (rd_beat == 2'd2) rd_beat <= 2'd0;
  end

endmodule
