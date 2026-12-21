// PS/2 键盘控制器 (APB slave, 映射到 0x1001_1000~0x1001_1007)。
// 寄存器映射: 0x0 = 8 位键盘扫描码 (读出后自动弹出), 无按键信息时读出 0; 其他保留。
// PS/2 帧: 起始位(0) + 8 位数据(LSB 先) + 奇校验位 + 停止位(1), 共 11 位,
//          主机在 ps2_clk 的下降沿采样 ps2_data (键盘产生时钟)。
// 说明: 相比让硬件把扫描码翻译成 AM 键码, 这里只上报原始扫描码, 翻译交给软件,
//       与讲义"降低硬件复杂度、提升灵活性"的建议一致。
module ps2_top_apb(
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

  input         ps2_clk,
  input         ps2_data
);

  // ---- PS/2 接收: 11 位帧移位 ----
  reg        clk_d;
  reg [10:0] shift;
  reg [3:0]  bitcnt;
  wire       clk_fall = clk_d & ~ps2_clk;      // ps2_clk 下降沿采样
  wire [10:0] next_shift = {ps2_data, shift[10:1]};

  // ---- 4 深度 FIFO (暂存扫描码, 读后弹出) ----
  reg [7:0] fifo [0:3];
  reg [2:0] wptr, rptr;
  wire      empty = (wptr == rptr);
  wire      full  = ((wptr - rptr) == 3'd4);

  // ---- APB 访问 ----
  wire access = in_psel && in_penable;
  reg  pready_r;

  always @(posedge clock) begin
    clk_d    <= ps2_clk;
    pready_r <= access;

    if (reset) begin
      clk_d  <= 1'b1;
      bitcnt <= 4'd0;
      shift  <= 11'd0;
      wptr   <= 3'd0;
      rptr   <= 3'd0;
    end else begin
      if (clk_fall) begin
        if (bitcnt == 4'd0) begin
          // 等待起始位: 只有 data=0 才认为一帧开始 (忽略空闲/杂散下降沿, 与 NVBoard 发送器对齐)
          if (ps2_data == 1'b0) begin
            shift  <= next_shift;
            bitcnt <= 4'd1;
          end
        end else begin
          shift <= next_shift;
          if (bitcnt == 4'd10) begin
            bitcnt <= 4'd0;
            // 完成一帧: next_shift[0]=起始(0), [8:1]=数据, [9]=校验, [10]=停止(1)
            if (next_shift[10] == 1'b1 && !full) begin
              fifo[wptr[1:0]] <= next_shift[8:1];
              wptr <= wptr + 3'd1;
            end
          end else begin
            bitcnt <= bitcnt + 4'd1;
          end
        end
      end

      // 读完成时弹出 FIFO 头部 (pready_r 为 access 延迟一拍, 其有效周期即访问完成周期)
      if (access && pready_r && !in_pwrite && in_paddr[3:2] == 2'd0 && !empty)
        rptr <= rptr + 3'd1;
    end
  end

  assign in_prdata  = (in_paddr[3:2] == 2'd0 && !empty) ? {24'b0, fifo[rptr[1:0]]} : 32'b0;
  assign in_pready  = pready_r;
  assign in_pslverr = 1'b0;

endmodule
