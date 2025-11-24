class bus_ctrl_env extends uvm_env;
    `uvm_component_utils(bus_ctrl_env)

    bus_ctrl_agt agt;
    bus_ctrl_scb scb;
    bus_ctrl_cov cov;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      // By default is always activen(Agent) (Optional)
      uvm_config_db#(uvm_active_passive_enum)::set(this, "agt", "is_active", UVM_ACTIVE);
      agt = bus_ctrl_agt::type_id::create("agt", this);
      scb = bus_ctrl_scb::type_id::create("scb", this);
      cov = bus_ctrl_cov::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agt.agt_ae.connect(scb.scb_ae);
      agt.agt_ae.connect(cov.analysis_export);
    endfunction
endclass