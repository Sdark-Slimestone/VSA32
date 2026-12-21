// bitrev: SPI slave #7。接收 8 位输入, 输出其位翻转结果 (8 位)。
// 约定: MSB 先; 上升沿采样 MOSI; 上升沿后(下降沿)装载反转值并逐位移出; ss 高(未选中)空闲。
module bitrev (
  input  sck,
  input  ss,
  input  mosi,
  output miso
);
  reg [7:0] in_sh;
  reg [7:0] out_sh;
  reg [3:0] counter;
  reg       sending;

  assign miso = ss ? 1'b1 : (sending ? out_sh[7] : 1'b1);


  // 上升沿: 采样输入 (前 8 位, MSB 先)
  always @(posedge sck or posedge ss) begin
    if (ss) begin
      in_sh   <= 8'd0;
      counter <= 4'd0;
    end else if (counter < 4'd8) begin
      in_sh   <= {in_sh[6:0], mosi};
      counter <= counter + 4'd1;
    end
  end

  // 下降沿: 输入完成后装载反转值 (MSB 先), 之后逐位移出
  always @(negedge sck or posedge ss) begin
    if (ss) begin
      out_sh  <= 8'd0;
      sending <= 1'b0;
    end else if (!sending && counter == 4'd8) begin
      sending <= 1'b1;
      out_sh  <= {in_sh[0], in_sh[1], in_sh[2], in_sh[3], in_sh[4], in_sh[5], in_sh[6], in_sh[7]};
    end else if (sending) begin
      out_sh <= {out_sh[6:0], 1'b1};
    end
  end
endmodule
