// GPIO 控制器 (APB slave, 0x1000_2000~0x1000_200f)。
// 寄存器映射: 0x0 = 16 位 LED 输出; 0x4 = 16 位拨码开关输入; 0x8 = 32 位(每 4 位驱动 1 个 7 段数码管)。
module gpio_top_apb(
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

  output [15:0] gpio_out,
  input  [15:0] gpio_in,
  output [7:0]  gpio_seg_0,
  output [7:0]  gpio_seg_1,
  output [7:0]  gpio_seg_2,
  output [7:0]  gpio_seg_3,
  output [7:0]  gpio_seg_4,
  output [7:0]  gpio_seg_5,
  output [7:0]  gpio_seg_6,
  output [7:0]  gpio_seg_7
);

  reg [15:0] led;
  reg [31:0] seg;
  reg        pready_r;

  assign gpio_out = led;

  // 7 段译码 (bit0=a ... bit6=g, bit7=dp, 高有效)
  function [7:0] seg7(input [3:0] d);
    case (d)
      4'h0: seg7 = 8'b00111111;
      4'h1: seg7 = 8'b00000110;
      4'h2: seg7 = 8'b01011011;
      4'h3: seg7 = 8'b01001111;
      4'h4: seg7 = 8'b01100110;
      4'h5: seg7 = 8'b01101101;
      4'h6: seg7 = 8'b01111101;
      4'h7: seg7 = 8'b00000111;
      4'h8: seg7 = 8'b01111111;
      4'h9: seg7 = 8'b01101111;
      4'ha: seg7 = 8'b01110111;
      4'hb: seg7 = 8'b01111100;
      4'hc: seg7 = 8'b00111001;
      4'hd: seg7 = 8'b01011110;
      4'he: seg7 = 8'b01111001;
      4'hf: seg7 = 8'b01110001;
    endcase
  endfunction

  assign gpio_seg_0 = seg7(seg[3:0]);
  assign gpio_seg_1 = seg7(seg[7:4]);
  assign gpio_seg_2 = seg7(seg[11:8]);
  assign gpio_seg_3 = seg7(seg[15:12]);
  assign gpio_seg_4 = seg7(seg[19:16]);
  assign gpio_seg_5 = seg7(seg[23:20]);
  assign gpio_seg_6 = seg7(seg[27:24]);
  assign gpio_seg_7 = seg7(seg[31:28]);

  // 写
  always @(posedge clock) begin
    if (reset) begin
      led      <= 16'd0;
      seg      <= 32'd0;
      pready_r <= 1'b0;
    end else begin
      pready_r <= in_psel && in_penable;
      if (in_psel && in_penable && in_pwrite) begin
        case (in_paddr[3:2])
          2'd0: led <= in_pwdata[15:0];
          2'd2: seg <= in_pwdata;
          default: ;
        endcase
      end
    end
  end

  // 读
  reg [31:0] rdata;
  always @(*) begin
    case (in_paddr[3:2])
      2'd0:    rdata = {16'b0, led};
      2'd1:    rdata = {16'b0, gpio_in};
      2'd2:    rdata = seg;
      default: rdata = 32'b0;
    endcase
  end

  assign in_pready  = pready_r;
  assign in_prdata  = rdata;
  assign in_pslverr = 1'b0;

endmodule
