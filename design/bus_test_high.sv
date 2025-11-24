class bus_test_high extends bus_test;
	`uvm_component_utils(bus_test_high)

	bus_ctrl_high_prio_seq hseq;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	task run_phase(uvm_phase phase);
		hseq = bus_ctrl_high_prio_seq::type_id::create("hseq");

		`uvm_info("TEST", "Lauching the sequence", UVM_MEDIUM)
		phase.raise_objection(this);
			hseq.start(env.agt.sqr);
		phase.drop_objection(this);
	endtask
endclass
