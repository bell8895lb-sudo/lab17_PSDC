class bus_ctrl_sqr extends uvm_sequencer #(bus_ctrl_tran);
   `uvm_component_utils(bus_ctrl_sqr)

   function new(string name, uvm_component parent);
      super.new(name, parent);
   endfunction
endclass

