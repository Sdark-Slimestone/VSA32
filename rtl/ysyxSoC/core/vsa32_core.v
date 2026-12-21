// ============================================================
// VSA32 core placeholder for ysyxSoC integration.
// Copy/rename your core into this file (module vsa32_core) or replace
// this file with your core; keep port names/directions exact.
// This stub drives AXI4 master outputs idle; it will not fetch.
// Port list follows ysyxSoC/spec/cpu-interface.md (2407 B2).
// ============================================================
module vsa32_core (
  input  wire        clock,
  input  wire        reset,          // active high
  input  wire        io_master_awready,
  output wire        io_master_awvalid,
  output wire [3:0]  io_master_awid,
  output wire [31:0] io_master_awaddr,
  output wire [7:0]  io_master_awlen,
  output wire [2:0]  io_master_awsize,
  output wire [1:0]  io_master_awburst,
  input  wire        io_master_wready,
  output wire        io_master_wvalid,
  output wire [31:0] io_master_wdata,
  output wire [3:0]  io_master_wstrb,
  output wire        io_master_wlast,
  input  wire        io_master_bvalid,
  input  wire [3:0]  io_master_bid,
  input  wire [1:0]  io_master_bresp,
  output wire        io_master_bready,
  input  wire        io_master_arready,
  output wire        io_master_arvalid,
  output wire [3:0]  io_master_arid,
  output wire [31:0] io_master_araddr,
  output wire [7:0]  io_master_arlen,
  output wire [2:0]  io_master_arsize,
  output wire [1:0]  io_master_arburst,
  input  wire        io_master_rvalid,
  input  wire [3:0]  io_master_rid,
  input  wire [31:0] io_master_rdata,
  input  wire [1:0]  io_master_rresp,
  input  wire        io_master_rlast,
  output wire        io_master_rready,
  input  wire        io_interrupt,
  output wire        io_slave_awready,
  input  wire        io_slave_awvalid,
  input  wire [3:0]  io_slave_awid,
  input  wire [31:0] io_slave_awaddr,
  input  wire [7:0]  io_slave_awlen,
  input  wire [2:0]  io_slave_awsize,
  input  wire [1:0]  io_slave_awburst,
  output wire        io_slave_wready,
  input  wire        io_slave_wvalid,
  input  wire [31:0] io_slave_wdata,
  input  wire [3:0]  io_slave_wstrb,
  input  wire        io_slave_wlast,
  output wire        io_slave_bvalid,
  output wire [3:0]  io_slave_bid,
  output wire [1:0]  io_slave_bresp,
  input  wire        io_slave_bready,
  output wire        io_slave_arready,
  input  wire        io_slave_arvalid,
  input  wire [3:0]  io_slave_arid,
  input  wire [31:0] io_slave_araddr,
  input  wire [7:0]  io_slave_arlen,
  input  wire [2:0]  io_slave_arsize,
  input  wire [1:0]  io_slave_arburst,
  output wire        io_slave_rvalid,
  output wire [3:0]  io_slave_rid,
  output wire [31:0] io_slave_rdata,
  output wire [1:0]  io_slave_rresp,
  output wire        io_slave_rlast,
  input  wire        io_slave_rready
);
  assign io_master_awvalid = 1'b0;
  assign io_master_awid    = 4'b0;
  assign io_master_awaddr  = 32'b0;
  assign io_master_awlen   = 8'b0;
  assign io_master_awsize  = 3'b0;
  assign io_master_awburst = 2'b0;
  assign io_master_wvalid  = 1'b0;
  assign io_master_wdata   = 32'b0;
  assign io_master_wstrb   = 4'b0;
  assign io_master_wlast   = 1'b0;
  assign io_master_bready  = 1'b0;
  assign io_master_arvalid = 1'b0;
  assign io_master_arid    = 4'b0;
  assign io_master_araddr  = 32'b0;
  assign io_master_arlen   = 8'b0;
  assign io_master_arsize  = 3'b0;
  assign io_master_arburst = 2'b0;
  assign io_master_rready  = 1'b0;
  assign io_slave_awready  = 1'b0;
  assign io_slave_wready   = 1'b0;
  assign io_slave_bvalid   = 1'b0;
  assign io_slave_bid      = 4'b0;
  assign io_slave_bresp    = 2'b0;
  assign io_slave_arready  = 1'b0;
  assign io_slave_rvalid   = 1'b0;
  assign io_slave_rid      = 4'b0;
  assign io_slave_rdata    = 32'b0;
  assign io_slave_rresp    = 2'b0;
  assign io_slave_rlast    = 1'b0;
endmodule
