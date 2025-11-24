class bus_ctrl_agt extends uvm_agent;
   `uvm_component_utils(bus_ctrl_agt)

   uvm_analysis_export #(bus_ctrl_tran) agt_ae;

   bus_ctrl_drv  drv;
   bus_ctrl_mon  mon;
   bus_ctrl_sqr  sqr;

   function new(string name, uvm_component parent);
      super.new(name, parent);
      agt_ae = new("agt_ae", this);
   endfunction

   function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      mon = bus_ctrl_mon::type_id::create("mon", this);
      
      if (get_is_active() == UVM_ACTIVE) begin
         drv = bus_ctrl_drv::type_id::create("drv", this);
         sqr = bus_ctrl_sqr::type_id::create("sqr", this);
      end
   endfunction

   function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);

      // Connect monitor to agent
      mon.mon_ap.connect(agt_ae);
      if (get_is_active() == UVM_ACTIVE) begin
         drv.seq_item_port.connect(sqr.seq_item_export);
      end

   endfunction
endclass
