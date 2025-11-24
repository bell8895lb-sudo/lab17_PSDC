class bus_test_low extends bus_test;
	`uvm_component_utils(bus_test_low)

	bus_ctrl_low_prio_seq lseq;

	function new(string name, uvm_component parent);
		super.new(name, parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	endfunction

	task run_phase(uvm_phase phase);
		lseq = bus_ctrl_low_prio_seq::type_id::create("lseq");

		`uvm_info("TEST", "Lauching the sequence", UVM_MEDIUM)
		phase.raise_objection(this);
			lseq.start(env.agt.sqr);
		phase.drop_objection(this);
	endtask
endclass
