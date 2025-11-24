import uvm_pkg::*;
`include "uvm_macros.svh"

interface bus_ctrl_if;
  logic reset_n;   // Input to DUT (driven by testbench)
  logic [7:0] addr;
  logic [31:0] wdata;
  logic write;
  logic valid;
  logic clk;
  // DUT Driven Signal
  logic [31:0] rdata;
  logic ready;

  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    output reset_n, addr, wdata, write, valid;  // Driver drives these
    input rdata, ready;            // Driver observes these
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input reset_n, addr, wdata, write, valid, rdata, ready;
  endclocking

  task automatic init_tb();
    reset_n = 0;
    addr = 8'h0;
    wdata = 32'h0;
    write = 0;
    valid = 0;
  endtask

  initial init_tb();
  // R2.1 & R2.2
  property ready_after_valid_and_notready;
    @(posedge clk) disable iff(!reset_n)
    (valid && !ready) |=> ready;
  endproperty

  AST_R21_R22: assert property (ready_after_valid_and_notready) else
    `uvm_error("AST_R21_R22", "ready_after_valid_and_notready failed")
endinterface
