// PSRAM 颗粒仿真行为模型 (IS66WVS4M8ALL, 4MB)。
// 上电处于基础 SPI 模式: 收到命令 0x35 (8 周期, 1bit/SCK on dio[0]) 后进入 QPI 模式。
// QPI 模式 (4-4-4):
//   - Quad IO Read  (0xEB): 命令 2 nibble + 地址 24bit(6 nibble) + 6 dummy + 4 字节数据(8 nibble)
//   - Quad IO Write (0x38): 命令 2 nibble + 地址 + 数据 (无 dummy)
// 全程 MSB 先; 控制器在 sck 下降沿驱动/采样, 故 slave 在上升沿采样/驱动。
module psram (
  input  sck,
  input  ce_n,
  inout  [3:0] dio
);

  reg [7:0] mem [0:4194303];   // 4MB

  reg [7:0]  cnt;
  reg [7:0]  cmd;
  reg [23:0] addr;
  reg [3:0]  dout;
  reg        douten;
  reg        rd, wr, qpi;
  reg [3:0]  nib_hi;
  reg        half;

  assign dio = douten ? dout : 4'bz;
  wire [3:0] din = dio;

  // QPI 读数据阶段: cnt 14..21
  wire [1:0]  ridx  = (cnt - 8'd14) >> 1;
  wire        rhi   = ~(cnt - 8'd14) & 1'b1;
  wire [23:0] raddr = addr + {22'b0, ridx};

  always @(posedge sck or posedge ce_n) begin
    if (ce_n) begin
      cnt <= 8'd0; cmd <= 8'd0; addr <= 24'd0;
      dout <= 4'd0; douten <= 1'b0;
      rd <= 1'b0; wr <= 1'b0; nib_hi <= 4'd0; half <= 1'b0;
    end else if (qpi) begin
      // QPI: 命令 2 周期 (4 bit/周期)
      if (cnt < 8'd2) begin
        cmd <= {cmd[3:0], din};
      end else begin
        if (cnt == 8'd2) begin
          rd <= (cmd == 8'hEB);
          wr <= (cmd == 8'h38);
        end
        if (cnt < 8'd8) begin
          addr <= {addr[19:0], din};
        end else if (rd) begin
          if (cnt >= 8'd14 && cnt <= 8'd21) begin
            douten <= 1'b1;
            dout   <= rhi ? mem[raddr[21:0]][7:4] : mem[raddr[21:0]][3:0];
          end else begin
            douten <= 1'b0;
          end
        end else if (wr) begin
          if (!half) begin nib_hi <= din; half <= 1'b1; end
          else begin mem[addr[21:0]] <= {nib_hi, din}; addr <= addr + 24'd1; half <= 1'b0; end
        end
      end
      cnt <= cnt + 8'd1;
    end else begin
      // SPI: 命令 8 周期 (1 bit/周期 on dio[0])
      if (cnt < 8'd8) begin
        cmd <= {cmd[6:0], din[0]};
      end else if (cnt == 8'd8) begin
        if (cmd == 8'h35) qpi <= 1'b1;   // 进入 QPI 模式
      end
      cnt <= cnt + 8'd1;
    end
  end

endmodule
