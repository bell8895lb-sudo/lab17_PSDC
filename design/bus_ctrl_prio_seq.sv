class bus_ctrl_high_prio_seq extends bus_ctrl_seq;
	`uvm_object_utils(bus_ctrl_high_prio_seq)

	int s_type_int;

	function new(string name = "bus_ctrl_high_prio_seq");
		super.new(name);
		s_type_int = 2'b01; //High
	endfunction

	task body();
		`uvm_info(get_type_name(), "High Priority Sequence", UVM_MEDIUM)
		//`uvm_info(get_type_name(), "HP T1: Reserved mwmoey R/W",
		//UVM_MEDIUM)
		reserved_memory_ops();
	endtask

	task reserved_memory_ops;
		//super.write_read(8'hF0, 32'hF0BADBAD, "Reserved memory",
		//s_type_int);
		// super.send_seq(8'hF0, 32'hF0BADBAD, "Reserved memory", s_type_int, 1);
		// super.send_seq(8'hF0, 32'h0, "Reserved memory", s_type_int, 0);
		// super.send_seq(8'hF5, 32'hB2B2B2B2, "Reserved memory", s_type_int, 1);
		// super.send_seq(8'hF5, 32'h0, "Reserved memory", s_type_int, 0);
		random_memory_ops();
	endtask

	task random_memory_ops;
      int seed_value;
      int rand_addr;
      int rand_data;
	  string location_p = "Reserved memory";

      for (int i = 0; i < 100; i++) begin
		rand_addr = $urandom_range(8'hFF, 8'hF0);
      	rand_data = $urandom();
        super.send_seq(rand_addr, rand_data, location_p, s_type_int, 1);
        super.send_seq(rand_addr, rand_data, location_p, s_type_int, 0);
      end
   endtask
endclass

class bus_ctrl_low_prio_seq extends bus_ctrl_seq;
	`uvm_object_utils(bus_ctrl_low_prio_seq)

	int s_type_int;


	function new(string name = "bus_ctrl_low_prio_seq");
		super.new(name);
		s_type_int = 2'b10;
	endfunction

	task body();
		`uvm_info(get_type_name(), "Low Priority Sequence", UVM_MEDIUM)

		//`uvm_info(get_type_name(), "LP T1: Status register R/W",
		//UVM_MEDIUM)
		//status_register_ops();
		//`uvm_info(get_type_name(), "LP T2: Control register R/W",
		//UVM_MEDIUM)
		control_register_ops();
		//`uvm_info(get_type_name(), "LP T3: Status register R/W",
		//UVM_MEDIUM)
		//status_register_ops();
	endtask

	// task status_register_ops;
	// 	super.send_seq(8'hB0, 32'h0, "Status register", s_type_int, 0);
	// endtask

	task control_register_ops;
		random_memory_ops();
	endtask

	task random_memory_ops;
      int seed_value;
      int rand_addr;
      int rand_data;
	  string location_p = "Status register";

      for (int i = 0; i < 100; i++) begin
		rand_addr = $urandom_range(8'hBF, 8'hB0);
      	rand_data = $urandom();
        super.send_seq(rand_addr, rand_data, location_p, s_type_int, 1);
        super.send_seq(rand_addr, rand_data, location_p, s_type_int, 0);
      end
   endtask

endclass


