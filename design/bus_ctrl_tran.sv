class bus_ctrl_tran extends uvm_sequence_item;
   //Way to declare input and the signal needed in the testbench
   rand bit [7:0] addr;
   rand bit [31:0] wdata;
   rand bit [31:0] exp_data;
   rand bit write;
   rand bit valid;
   bit [31:0] rdata;
   bit reset_n;
   bit clk;
   bit ready;
   bit error;
   int seq_count;
   int seq_index;
   int seq_type_int;
   int seq_dir_int;
   string seq_type;
   string seq_dir;
   int seq_int;

   `uvm_object_utils_begin(bus_ctrl_tran)
      `uvm_field_int(addr, UVM_ALL_ON | UVM_HEX)
      `uvm_field_int(wdata, UVM_ALL_ON | UVM_HEX)
      `uvm_field_int(exp_data, UVM_ALL_ON | UVM_HEX)
      `uvm_field_int(write, UVM_ALL_ON)
      `uvm_field_int(valid, UVM_ALL_ON)
      `uvm_field_int(rdata, UVM_ALL_ON | UVM_HEX)
      `uvm_field_int(reset_n, UVM_ALL_ON)
      `uvm_field_int(clk, UVM_ALL_ON)
      `uvm_field_int(ready, UVM_ALL_ON)
      `uvm_field_int(error, UVM_ALL_ON)
      `uvm_field_int(seq_count, UVM_ALL_ON)
      `uvm_field_int(seq_index, UVM_ALL_ON)
      `uvm_field_int(seq_type_int, UVM_ALL_ON)
      `uvm_field_int(seq_dir_int, UVM_ALL_ON)
      `uvm_field_string(seq_type, UVM_ALL_ON)
      `uvm_field_string(seq_dir, UVM_ALL_ON)
      `uvm_field_int(seq_int, UVM_ALL_ON)
   `uvm_object_utils_end

   function new(string name = "bus_ctrl_tran");
      super.new(name);
   endfunction

   function string c2s(); //Convert to string
     return $sformatf("%s %0d/%0d %s addr=0x%2h wdata=0x%8h rdata=0x%8h valid=%0b ready=%0b error=%0b",
                       seq_type, seq_index, seq_count, write ? "WR" : "RD", addr, wdata, rdata, valid, ready, error);
   endfunction 

   function string c2s_scb();
     return $sformatf("%s %0d/%0d %s addr=0x%2h wdata=0x%8h rdata=0x%8h exp_data=0x%8h",
                       seq_type, seq_index, seq_count, write ? "WR" : "RD", addr, wdata, rdata, exp_data);
   endfunction 

   function string c2s_seq();
     return $sformatf("%s %0d/%0d %s addr=0x%2h wdata=0x%8h rdata=0x%8h valid=%0b ready=%0b error=%0b type=%2b dir=%0b",
                       seq_type, seq_index, seq_count, write ? "WR" : "RD", addr, wdata, rdata, valid, ready, error, seq_type_int, seq_dir_int);
   endfunction 
endclass
