// VGA 控制器 (APB slave, 帧缓冲映射到 0x2100_0000~0x211f_ffff, 分辨率 640x480)。
//   - APB 写: 按 pstrb 字节使能写入内部帧缓冲 (每个像素 4 字节, 高 24 位为 RGB)。
//   - APB 读: 读回帧缓冲字。
//   - VGA 扫描: 连续按行扫描帧缓冲, 在有效区域输出 RGB, 并产生 hsync/vsync/valid。
// NVBoard 只把 vga_valid 当作"有效像素推进信号"(valid 高时填充一个像素), 不使用同步信号,
// 因此关键是每帧输出恰好 640*480 个有效像素且顺序正确。帧缓冲此处用简单 SRAM 实现,
// 真实流片中直接这样实现成本高 (1.2MB SRAM), 讲义已提示可改为在内存中分配帧缓冲。
module vga_top_apb(
  input         clock,
  input         reset,
  input  [31:0] in_paddr,
  input         in_psel,
  input         in_penable,
  input  [2:0]  in_pprot,
  input         in_pwrite,
  input  [31:0] in_pwdata,
  input  [3:0]  in_pstrb,
  output        in_pready,
  output [31:0] in_prdata,
  output        in_pslverr,

  output [7:0]  vga_r,
  output [7:0]  vga_g,
  output [7:0]  vga_b,
  output        vga_hsync,
  output        vga_vsync,
  output        vga_valid
);

  localparam H_ACTIVE = 640, H_FRONT = 16, H_SYNC = 96, H_BACK = 48, H_TOTAL = 800;
  localparam V_ACTIVE = 480, V_FRONT = 10, V_SYNC = 2,  V_BACK = 33, V_TOTAL = 525;
  localparam DEPTH    = 640 * 480;      // 帧缓冲像素数 (307200)

  reg [31:0] fb [0:DEPTH-1];

  // ---- APB 访问 ----
  wire        access = in_psel && in_penable;
  reg         pready_r;
  wire [18:0] widx = in_paddr[20:2];    // 2MB 地址空间 / 4 = 512K 字

  always @(posedge clock) begin
    pready_r <= access;
    if (access && in_pwrite && (widx < DEPTH)) begin
      if (in_pstrb[0]) fb[widx][7:0]   <= in_pwdata[7:0];
      if (in_pstrb[1]) fb[widx][15:8]  <= in_pwdata[15:8];
      if (in_pstrb[2]) fb[widx][23:16] <= in_pwdata[23:16];
      if (in_pstrb[3]) fb[widx][31:24] <= in_pwdata[31:24];
    end
  end
  wire [31:0] rdata = (widx < DEPTH) ? fb[widx] : 32'b0;

  // ---- VGA 扫描计数 ----
  reg [9:0] hcnt, vcnt;
  always @(posedge clock) begin
    if (reset) begin
      hcnt <= 10'd0;
      vcnt <= 10'd0;
    end else if (hcnt == H_TOTAL - 1) begin
      hcnt <= 10'd0;
      vcnt <= (vcnt == V_TOTAL - 1) ? 10'd0 : vcnt + 10'd1;
    end else begin
      hcnt <= hcnt + 10'd1;
    end
  end

  wire        active = (hcnt < H_ACTIVE) && (vcnt < V_ACTIVE);
  wire [18:0] pidx   = active ? (vcnt * H_ACTIVE + hcnt) : 19'd0;

  reg         valid_d;
  reg [31:0]  pix_d;
  always @(posedge clock) begin
    valid_d <= active;
    pix_d   <= fb[pidx];
  end

  assign vga_valid = valid_d;
  assign vga_r     = pix_d[23:16];
  assign vga_g     = pix_d[15:8];
  assign vga_b     = pix_d[7:0];

  // 同步信号 (低有效)
  wire hsync_on = (hcnt >= H_ACTIVE + H_FRONT) && (hcnt < H_ACTIVE + H_FRONT + H_SYNC);
  wire vsync_on = (vcnt >= V_ACTIVE + V_FRONT) && (vcnt < V_ACTIVE + V_FRONT + V_SYNC);
  assign vga_hsync = ~hsync_on;
  assign vga_vsync = ~vsync_on;

  assign in_prdata  = rdata;
  assign in_pready  = pready_r;
  assign in_pslverr = 1'b0;

endmodule
