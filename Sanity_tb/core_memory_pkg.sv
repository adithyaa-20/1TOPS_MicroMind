// core_memory_pkg.sv
// AXI4-Lite request/response typedefs shared between RiscvTop and the
// core memory subsystem (instruction + data buses).
//
// FIX: `include "header.vh" added directly here so this package no
// longer depends on compile order (previously relied on some other
// file including header.vh first, which broke when the filelist/
// directory layout changed).
package core_memory_pkg;

  `include "header.vh"

  localparam int AXI_ADDR_WIDTH = `PC_WIDTH;
  localparam int AXI_DATA_WIDTH = `PC_WIDTH;
  localparam int AXI_STRB_WIDTH = AXI_DATA_WIDTH/8;

  // ---- Write address channel ----
  typedef struct packed {
    logic [AXI_ADDR_WIDTH-1:0] addr;
  } axi_lite_aw_t;

  // ---- Write data channel ----
  typedef struct packed {
    logic [AXI_DATA_WIDTH-1:0] data;
    logic [AXI_STRB_WIDTH-1:0] strb;
  } axi_lite_w_t;

  // ---- Read address channel ----
  typedef struct packed {
    logic [AXI_ADDR_WIDTH-1:0] addr;
  } axi_lite_ar_t;

  // ---- Read data channel ----
  typedef struct packed {
    logic [AXI_DATA_WIDTH-1:0] data;
    logic [1:0]                resp;
  } axi_lite_r_t;

  // ---- Write response channel ----
  typedef struct packed {
    logic [1:0] resp;
  } axi_lite_b_t;

  // ---- Full request bundle (master -> slave) ----
  typedef struct packed {
    axi_lite_aw_t aw;
    logic         aw_valid;
    axi_lite_w_t  w;
    logic         w_valid;
    logic         b_ready;
    axi_lite_ar_t ar;
    logic         ar_valid;
    logic         r_ready;
  } axi_lite_req_t;

  // ---- Full response bundle (slave -> master) ----
  typedef struct packed {
    logic        aw_ready;
    logic        w_ready;
    axi_lite_b_t b;
    logic        b_valid;
    logic        ar_ready;
    axi_lite_r_t r;
    logic        r_valid;
  } axi_lite_resp_t;

endpackage : core_memory_pkg
