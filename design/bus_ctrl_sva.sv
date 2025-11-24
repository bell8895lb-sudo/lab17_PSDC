module bus_ctrl_sva (
    input logic clk,
    input logic reset_n,

    // Bus interface signals
    input logic [7:0] addr,
    input logic [31:0] wdata,
    input logic [31:0] rdata,
    input logic write,
    input logic valid,
    input logic ready
);

  // R1.1
   property not_ready_after_reset_n;
    @(posedge clk) disable iff(!reset_n)
    $rose(reset_n) |-> !ready;
  endproperty

  AST_R11: assert property (not_ready_after_reset_n)
    `uvm_info("AST_R11", "not_ready_after_reset_n passed", UVM_MEDIUM)
     else
    `uvm_error("AST_R11", "not_ready_after_reset_n failed")
endmodule