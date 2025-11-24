class bus_test extends uvm_test;
   `uvm_component_utils(bus_test)

   // bus_ctrl_sqr sqr;
   // bus_driver drv;
   // bus_ctrl_seq seq;
   // bus_monitor mon;  // Lab 8
   bus_ctrl_env env;  

   // Lab 11
   // You may also increase the transaction count and delay to cause FIFO overflow
   // int seq_count = 8;
   // int seq_min_delay = 0,  seq_max_delay = 0;

   function new(string name, uvm_component parent);
      super.new(name, parent);
   endfunction

   function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = bus_ctrl_env::type_id::create("env", this);
      // mon = bus_monitor::type_id::create("mon", this);
      // sqr = bus_sequencer::type_id::create("sqr", this);
      // drv = bus_driver::type_id::create("drv", this);
      // env = bus_env::type_id::create("env", this);  // Lab 9
   endfunction
endclass

   // function void connect_phase(uvm_phase phase);
   //    super.connect_phase(phase);
   //    drv.drv_ap.connect(mon.mon_ai);  // Lab 8
   //    drv.seq_item_port.connect(sqr.seq_item_export);
   // endfunction

//    virtual task run_phase(uvm_phase phase);
//       seq = bus_ctrl_srq::type_id::create("seq");
//       seq.seq_count = this.seq_count;
//       seq.min_delay = this.seq_min_delay;
//       seq.max_delay = this.seq_max_delay;

//       `uvm_info("TEST", $sformatf("Starting sequences with config:\n\
//                                    count=%0d, delay=%0d-%0d",
//                                   seq.seq_count, seq.min_delay, seq.max_delay,
//                                   UVM_MEDIUM))

//       `uvm_info("TEST", "Launching the sequence", UVM_MEDIUM);
//       // sqr.set_arbitration(UVM_SEQ_ARB_STRICT_RANDOM);
//       phase.raise_objection(this);
//       seq.start(env.agt.sqr); 
//       //wait(env.consumer.num_processed + env.consumer.fifo_overflows == env.consumer.num_received);  // Important to avoid simulation ended before processing all the FIFO contents
//       phase.drop_objection(this);
//    endtask
// endclass

