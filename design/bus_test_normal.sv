class bus_test_normal extends bus_test;
    `uvm_component_utils(bus_test_normal)

    bus_ctrl_seq seq;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
    endfunction

    task run_phase(uvm_phase phase);
        seq = bus_ctrl_seq::type_id::create("seq");

        `uvm_info("TEST", "Launching the sequence", UVM_MEDIUM)
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass