`include "bus_ctrl_if.sv"
`include "bus_ctrl.sv"
`include "bus_ctrl_sva.sv"

module bus_ctrl_tb;
   import uvm_pkg::*;
   `include "uvm_macros.svh"

   initial $display(">>>>>>>> SIM TIME START: %0t", $time);
   final   $display(">>>>>>>> SIM TIME END  : %0t", $time);
   // Include all required files
   `include "bus_ctrl_tran.sv"
   `include "bus_ctrl_seq.sv"
   `include "bus_ctrl_prio_seq.sv"
   `include "bus_ctrl_sqr.sv"
   `include "bus_ctrl_drv.sv"
   `include "bus_ctrl_mon.sv"  
   `include "bus_ctrl_agt.sv"   
   `include "bus_ctrl_scb.sv" 
   `include "bus_ctrl_cov.sv"  
   `include "bus_ctrl_env.sv" 
   `include "bus_test.sv"
   `include "bus_test_normal.sv"
   `include "bus_test_high.sv"
   `include "bus_test_low.sv"

   bus_ctrl_if bus_if();
   
   bus_ctrl dut(
      .clk(bus_if.clk),
      .reset_n(bus_if.reset_n),
      .addr(bus_if.addr),
      .wdata(bus_if.wdata),
      .rdata(bus_if.rdata),
      .write(bus_if.write),
      .valid(bus_if.valid),
      .ready(bus_if.ready)
   );
   
   initial begin
      bus_if.clk = 0;
      forever #5 bus_if.clk = ~bus_if.clk;
   end
   
   
   initial begin
      uvm_config_db#(virtual bus_ctrl_if)::set(null, "*", "vif", bus_if);
      run_test();
   end

   initial begin
      $fsdbDumpfile("bus_sim.fsdb");
      $fsdbDumpSVA(0,bus_ctrl_tb);
      $fsdbDumpvars(0, bus_ctrl_tb);
   end

   always @(posedge bus_if.clk) begin
    if ($rose(bus_if.reset_n)) `uvm_info("TB", $sformatf("$rose(reset_n) detected at %0t", $time), UVM_MEDIUM);
   end
   always @(bus_if.reset_n) begin
      `uvm_info("TB", $sformatf("reset_n changed to %b at %0t", bus_if.reset_n, $time), UVM_MEDIUM)
   end
   // always @(bus_if.valid) begin
   //    `uvm_info("TB", $sformatf("valid changed to %b at %0t", bus_if.valid, $time), UVM_MEDIUM)
   // end
   bind bus_ctrl bus_ctrl_sva bus_ctrl_sva_inst (.*);

endmodule

