// define this macro to enable fast behavior simulation
// for flash by skipping SPI transfers
//`define FAST_FLASH

module spi_top_apb #(
  parameter flash_addr_start = 32'h30000000,
  parameter flash_addr_end   = 32'h3fffffff,
  parameter spi_ss_num       = 8
) (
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

  output                  spi_sck,
  output [spi_ss_num-1:0] spi_ss,
  output                  spi_mosi,
  input                   spi_miso,
  output                  spi_irq_out
);

`ifdef FAST_FLASH

wire [31:0] data;
parameter invalid_cmd = 8'h0;
flash_cmd flash_cmd_i(
  .clock(clock),
  .valid(in_psel && !in_penable),
  .cmd(in_pwrite ? invalid_cmd : 8'h03),
  .addr({8'b0, in_paddr[23:2], 2'b0}),
  .data(data)
);
assign spi_sck    = 1'b0;
assign spi_ss     = 8'b0;
assign spi_mosi   = 1'b1;
assign spi_irq_out= 1'b0;
assign in_pslverr = 1'b0;
assign in_pready  = in_penable && in_psel && !in_pwrite;
assign in_prdata  = data[31:0];

`else

// ===================== SPI 寄存器空间 直通 + flash 空间 XIP =====================
// APB 端口同时收到 SPI master 寄存器空间 (0x1000_1000~) 和 flash 空间 (0x3000_0000~)。
// 前者直通 spi_top; 后者由 XIP 状态机驱动 spi_top 取字。

wire is_flash = (in_paddr >= flash_addr_start) && (in_paddr <= flash_addr_end);
wire direct   = in_psel && !is_flash;      // 访问 SPI master 设备寄存器

// 送给 spi_top 的 wb 信号 (APB 直通 或 XIP FSM)
reg  [4:0]  x_adr;
reg  [31:0] x_dat_i;
reg  [3:0]  x_sel;
reg         x_we, x_stb, x_cyc;
wire [31:0] wb_dat_o;
wire        wb_ack, wb_int;

wire [4:0]  wb_adr_i = direct ? in_paddr[4:0] : x_adr;
wire [31:0] wb_dat_i = direct ? in_pwdata     : x_dat_i;
wire [3:0]  wb_sel_i = direct ? in_pstrb      : x_sel;
wire        wb_we_i  = direct ? in_pwrite     : x_we;
wire        wb_stb_i = direct ? in_psel       : x_stb;
wire        wb_cyc_i = direct ? in_penable    : x_cyc;

spi_top u0_spi_top (
  .wb_clk_i(clock),
  .wb_rst_i(reset),
  .wb_adr_i(wb_adr_i),
  .wb_dat_i(wb_dat_i),
  .wb_dat_o(wb_dat_o),
  .wb_sel_i(wb_sel_i),
  .wb_we_i (wb_we_i),
  .wb_stb_i(wb_stb_i),
  .wb_cyc_i(wb_cyc_i),
  .wb_ack_o(wb_ack),
  .wb_err_o(in_pslverr),
  .wb_int_o(wb_int),
  .ss_pad_o(spi_ss),
  .sclk_pad_o(spi_sck),
  .mosi_pad_o(spi_mosi),
  .miso_pad_i(spi_miso)
);
assign spi_irq_out = wb_int;

// ---- XIP 状态机: 依次写 DIV/SS/TX1/TX0/CTRL, 轮询 GO, 读 RX0 ----
// 每个 wb 事务 3 拍: t=0 发地址/数据, t=1 保持, t=2 收 ack 并前进。
localparam S_IDLE=0, S_DIV=1, S_SS=2, S_TX1=3, S_TX0=4, S_CTRL=5, S_POLL=6, S_RD=7, S_DONE=8;
reg [3:0]  st;
reg [1:0]  t;
reg [31:0] cmd_addr;
reg [31:0] rdword;
reg        done_r;

always @(posedge clock or posedge reset) begin
  if (reset) begin
    st <= S_IDLE; t <= 2'd0; cmd_addr <= 0; rdword <= 0; done_r <= 1'b0;
    x_adr <= 0; x_dat_i <= 0; x_sel <= 0; x_we <= 0; x_stb <= 0; x_cyc <= 0;
  end else begin
    done_r <= 1'b0;
    case (st)
      S_IDLE: begin
        x_stb <= 0; x_cyc <= 0;
        if (in_psel && !in_penable && is_flash && !in_pwrite) begin
          cmd_addr <= (32'h03 << 24) | (in_paddr & 32'h00ffffff);
          st <= S_DIV; t <= 2'd0;
        end
      end
      // 写 DIV = 1
      S_DIV: begin
        x_adr<=5'd20; x_dat_i<=32'd1; x_sel<=4'hf; x_we<=1'b1; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin x_stb<=0; x_cyc<=0; st<=S_SS; t<=2'd0; end else t<=t+2'd1;
      end
      // 写 SS = 1 (选 flash, slave 0)
      S_SS: begin
        x_adr<=5'd24; x_dat_i<=32'd1; x_sel<=4'hf; x_we<=1'b1; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin x_stb<=0; x_cyc<=0; st<=S_TX1; t<=2'd0; end else t<=t+2'd1;
      end
      // 写 TX1 = cmd + addr
      S_TX1: begin
        x_adr<=5'd4; x_dat_i<=cmd_addr; x_sel<=4'hf; x_we<=1'b1; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin x_stb<=0; x_cyc<=0; st<=S_TX0; t<=2'd0; end else t<=t+2'd1;
      end
      // 写 TX0 = 0
      S_TX0: begin
        x_adr<=5'd0; x_dat_i<=32'd0; x_sel<=4'hf; x_we<=1'b1; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin x_stb<=0; x_cyc<=0; st<=S_CTRL; t<=2'd0; end else t<=t+2'd1;
      end
      // 写 CTRL = CHAR_LEN=64 | GO | TX_NEGEDGE | ASS
      S_CTRL: begin
        x_adr<=5'd16; x_dat_i<=(32'd64 | (1<<8) | (1<<10) | (1<<13)); x_sel<=4'hf; x_we<=1'b1; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin x_stb<=0; x_cyc<=0; st<=S_POLL; t<=2'd0; end else t<=t+2'd1;
      end
      // 轮询 CTRL.GO
      S_POLL: begin
        x_adr<=5'd16; x_we<=1'b0; x_sel<=4'hf; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin
          if (!wb_dat_o[8]) begin x_stb<=0; x_cyc<=0; st<=S_RD; t<=2'd0; end
          else t<=2'd0;   // 仍在传输, 重新发起读
        end else t<=t+2'd1;
      end
      // 读 RX0
      S_RD: begin
        x_adr<=5'd0; x_we<=1'b0; x_sel<=4'hf; x_stb<=1'b1; x_cyc<=1'b1;
        if (t==2'd2) begin
          rdword <= wb_dat_o; x_stb<=0; x_cyc<=0; st<=S_DONE; t<=2'd0;
        end else t<=t+2'd1;
      end
      S_DONE: begin done_r <= 1'b1; st <= S_IDLE; end
      default: st <= S_IDLE;
    endcase
  end
end

// flash 模型输出做了字节序交换, 这里反转回来
wire [31:0] xip_data = {rdword[7:0], rdword[15:8], rdword[23:16], rdword[31:24]};

assign in_prdata  = direct ? wb_dat_o : xip_data;
assign in_pready  = direct ? wb_ack   : (st == S_DONE) || done_r;

`endif // FAST_FLASH

endmodule
