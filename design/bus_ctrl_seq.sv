class bus_ctrl_seq extends uvm_sequence #(bus_ctrl_tran);
   `uvm_object_utils(bus_ctrl_seq)

   static int count = 0;
   int index;
   int s_type_int;
   int s_dir_int;
   string s_type;
   string s_dir;
   int seq_index;
   int seq_count = 1;
   int seq_type;

   function new(string name = "bus_ctrl_seq");
      super.new(name);
      index = 0;
      s_type_int = 2'b00;
   endfunction

   task body();
      `uvm_info(get_type_name(), "Normal Priority Sequence", UVM_MEDIUM)
      // send_seq(8'h9F,32'hDEADBEEF,"Memory", s_type_int,1);
      // send_seq(8'h9F,32'h0,"Memory", s_type_int,0);
      // send_seq(8'h3E,32'hDA12BA34,"Memory", s_type_int,1);
      // send_seq(8'h3E,32'h0,"Memory", s_type_int,0);
      random_memory_ops();
   endtask

   virtual task send_seq(bit[7:0] addr_p, bit[31:0] data_p, string location_p, int s_type_int_p, int write_p);
      bus_ctrl_tran tr;

      case (s_type_int_p)
         2'b00: s_type = "normal";
         2'b01: s_type = "high";
         2'b10: s_type = "low";
         default: s_type = "normal";
      endcase

      `uvm_info(get_type_name(), $sformatf("seq_type=%s write=%0d addr=%2h data=%8h, %s location:%2h", s_type, write_p, addr_p, data_p, location_p, addr_p), UVM_HIGH)

      count++;
      index++;
      tr = bus_ctrl_tran::type_id::create("tr");
      start_item(tr);
      //assert(tr.randomize() with {
      // this.addr == addr_p;
      // wdata == data_p;
      // write == 1;
      // valid == 1;
      //});
      s_dir = write_p ? "WR": "RD";
      s_dir_int = write_p ? 1:0;
      tr.addr = addr_p;
      tr.wdata = data_p;
      tr.write = write_p;
      tr.valid = 1;
      tr.seq_count = count;
      tr.seq_index = index;
      tr.seq_type = s_type;
      tr.seq_type_int = s_type_int_p;
      tr.seq_dir = s_dir;
      tr.seq_dir_int = s_dir_int;

      `uvm_info(get_type_name(), $sformatf("Sent %s", tr.c2s_seq()), UVM_MEDIUM)
      finish_item(tr);
   endtask

   task random_memory_ops;
      int seed_value;
      int rand_addr;
      int rand_data;
      string location_p = "Memory";

      for (int i = 0; i < 100; i++) begin
         rand_addr = $urandom_range(8'h9F, 8'h00);
         rand_data = $urandom();
         if (i == 3) begin
            send_seq(8'hA3, 32'h0, location_p, s_type_int, 1);
            send_seq(rand_addr, rand_data, location_p, s_type_int, 1);
         end
         if (i == 30) begin
            send_seq(rand_addr, 32'h000000FF, location_p, s_type_int, 1);
            send_seq(rand_addr, rand_data, location_p, s_type_int, 1);
         end
         send_seq(rand_addr, rand_data, location_p, s_type_int, 1);
         send_seq(rand_addr, rand_data, location_p, s_type_int, 0);
      end
      //seed_value = 12345;
      //void'($urandom(seed_value));
      // write_read($urandom_range(8'h00,8'h9F), $urandom(), "Memory", s_type_int);
      // write_read($urandom_range(8'hC0,8'hEF), $urandom(), "Memory", s_type_int);
   endtask
endclass


   // task basic_memory_ops;
   //    write_read(8'h9F, 32'hDEADBEEF, "Memory", s_type_int);
   //    write_read(8'h08, 32'h12345678, "Memory", s_type_int);
   //    write_read(8'h7F, 32'hA5A5A5A5, "Memory", s_type_int);
   //    send_seq(8'hB0, 32'h0, "Memory", s_type_int, 0)
   //    write_read(8'hEF, 32'hFFFFFFFF, "Memory", s_type_int);
   // endtask


   // virtual task write_read(bit [7:0] addr_p, bit [31:0] data_p, string location_p, int s_type_int_p);
   //    send_seq(addr_p, data_p, location_p, s_type_int_p, 1);
   //    send_seq(addr_p, data_p, location_p, s_type_int_p, 0);
   // endtask