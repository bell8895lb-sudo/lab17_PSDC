class bus_ctrl_scb extends uvm_component;
    `uvm_component_utils(bus_ctrl_scb)
    
    // Use implementation port to receive transactions
    uvm_analysis_export #(bus_ctrl_tran) scb_ae;
    uvm_tlm_analysis_fifo #(bus_ctrl_tran) scb_fifo;
  
    // logic [31:0] scb_mem[256];
    // logic [31:0] scb_control_reg;
    // logic [31:0] scb_status_reg;
    // int passed_count = 0;
    // int failed_count = 0;
    bit [7:0] prev_addr;
    bit [7:0] prev_wr;
    int err_no;
    
    function new(string name, uvm_component parent);
        super.new(name, parent);
    //    scb_ai = new("scb_ai", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        scb_ae = new("scb_ae", this);
        scb_fifo = new("scb_fifo", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        scb_ae.connect(scb_fifo.analysis_export);
    endfunction

    virtual task run_phase(uvm_phase phase);
        bus_ctrl_tran tr_drv;
        bus_ctrl_tran tr_dut;
        bus_ctrl_tran tr_dut_st;
       
        tr_dut_st = bus_ctrl_tran::type_id::create("tr_dut_st");

        forever begin

          scb_fifo.get(tr_drv);  // 1st = driver
          scb_fifo.get(tr_dut);  // 2nd = monitor
          `uvm_info("SCOREBOARD",$sformatf("DRV Check %s", tr_drv.c2s()), UVM_MEDIUM)
          `uvm_info("SCOREBOARD",$sformatf("DUT Check %s", tr_dut.c2s()), UVM_MEDIUM)
        
            case(tr_drv.addr[7:4])
              4'hA: begin
              end
              4'hB: begin
                      if (tr_drv.seq_dir == "WR") begin
                        err_no++;
                        `uvm_error("SCOREBOARD", "No write to the status register is allowed")
                      end
                      if (tr_drv.seq_dir == "RD") begin
                      end
              end
              4'hF: begin
              end
              default: begin
                      if (tr_drv.seq_dir == "WR") begin
                        tr_dut_st.exp_data = tr_drv.wdata;
                      end else
                      if (tr_drv.seq_dir == "RD") begin
                        if (!prev_wr) begin
                          `uvm_error("SCOREBOARD", $sformatf("MEMORY: No prior WR operation"))
                        end else
                        if (tr_dut.addr != prev_addr) begin
                          `uvm_error("SCOREBOARD", $sformatf("MEMORY: The RD addr %8h != prior WR addr %8h", tr_dut.addr, prev_addr))
                        end else 
                        if (tr_dut_st.exp_data != tr_dut.rdata) begin
                          `uvm_error("SCOREBOARD", $sformatf("MEMORY: The RD data %8h != prior WR data %8h", tr_dut_st.exp_data, tr_dut.rdata))
                        end
                      end
              end
            endcase
            prev_addr = tr_drv.addr;
            if (tr_drv.seq_dir == "WR") prev_wr = 1;
        end
    endtask
        
    virtual function void report_phase(uvm_phase phase);
    	super.report_phase(phase);
      `uvm_info("SCB", "---------------------------------------------", UVM_NONE)
      `uvm_info("SCB", $sformatf(" Errors Detected        : %0d", err_no), UVM_NONE)
      `uvm_info("SCB", $sformatf(" Last Write Address     : 0x%02h", prev_addr), UVM_NONE)
      `uvm_info("SCB", $sformatf(" Has Prior Write        : %0d", prev_wr), UVM_NONE)
      `uvm_info("SCB", "---------------------------------------------", UVM_NONE)
    endfunction
endclass

          // In run_phase
            // if (tr_dut.write)
            //     handle_write(tr_dut);
            // else
            //     handle_read(tr_dut, tr_drv);

    // function void handle_write(bus_ctrl_tran tr);
    //     case (tr.addr[7:4])
    //         4'hA: scb_control_reg = tr.wdata;
    //         4'hB: ;   // ignore writes to status
    //         4'hF: ;   // reserved
    //         default: scb_mem[tr.addr] = tr.wdata;
    //     endcase

    //     // DUT behavior: status updated on every write
    //     scb_status_reg[31] = 1;
    //     scb_status_reg[7:0] = tr.addr;
    // endfunction

    // function void handle_read(bus_ctrl_tran tr_dut, bus_ctrl_tran tr_drv);
    //     logic [31:0] expected;

    //     // expected depends on address region
    //     case (tr_dut.addr[7:4])
    //         4'hA : expected = scb_control_reg;
    //         4'hB : expected = scb_status_reg;
    //         4'hF : expected = 32'h0;
    //         default: expected = scb_mem[tr_dut.addr];
    //     endcase

    //     // comparison
    //     if (tr_dut.rdata !== expected) begin
    //         failed_count++;
    //         `uvm_error("SCB",
    //             $sformatf("READ ERROR @%02h expected=%08h got=%08h (drv wdata=%08h)",
    //             tr_dut.addr, expected, tr_dut.rdata, tr_drv.wdata));
    //     end
    //     else begin
    //         passed_count++;
    //     end

    //     // DUT clears status after reading region B
    //     if (tr_dut.addr[7:4] == 4'hB)
    //         scb_status_reg = 32'h0;
    // endfunction


    

    // typedef enum { A, B, F, O, T } chk_counter_type;
    // typedef enum { WR, RD, WR_RD } prc_counter_type;
    // int err[5] = '{0, 0, 0, 0, 0};
    // int pas[5] = '{0, 0, 0, 0, 0};
    // int prc[3] = '{0, 0, 0};
    // int num_items;
    // int match_st = 0;
    // int error_st = 0;
    // chk_counter_type c_type;
    // prc_counter_type p_type;

    // virtual task run_phase(uvm_phase phase);
    //     bus_ctrl_tran tr_drv;
    //     bus_ctrl_tran tr_dut;
    //     bus_ctrl_tran tr_dut_st;

    //     forever begin
    //         scb_fifo.get(tr_drv);
    //         scb_fifo.get(tr_dut);

    //         tr_dut_st = bus_ctrl_tran::type_id::create("tr_dut_st");
    //          if (tr_dut.write) begin
    //           prc[WR]++;
    //           prc[WR_RD]++;
    //          end
    //          else begin
    //           prc[RD]++;
    //           prc[WR_RD]++;

    //           `uvm_info("SCOREBOARD", $sformatf("Check %s", tr_drv.c2s()), UVM_HIGH)
    //           `uvm_info("SCOREBOARD", $sformatf("Check %s", tr_dut.c2s()), UVM_MEDIUM)

    //           case (tr_dut.addr[7:4])
    //             4'hA: begin
    //                     if (tr_dut.seq_dir == "RD") match_st = compare_write_read_data(tr_dut, tr_drv, A);
    //                   end
    //             4'hB: begin
    //                     if (tr_dut.seq_dir == "RD") begin
    //                       if (prc[WR] > 0) begin
    //                         tr_dut_st.exp_data[7:0] = prev_addr;
    //                         tr_dut_st.exp_data[31]  = 1'b1;
    //                         if (!match_st) begin
    //                           tr_dut_st.exp_data[30] = 1'b1;
    //                           end
    //                         if (error_st) begin
    //                           tr_dut_st.exp_data[30] = 1'b1;
    //                         end
    //                         end else begin
    //                           tr_dut_st.exp_data[7:0] = 8'b0;
    //                         end
    //                         compare_write_read_data(tr_dut, tr_dut_st, B);
    //                     end
    //                     match_st = 0;
    //                     error_st = 0;
    //                   end
    //             4'hF: begin
    //                     error_st = tr_dut.error;
    //                   end
    //             default: begin
    //                       if (tr_dut.seq_dir == "RD") match_st = compare_write_read_data(tr_dut, tr_drv, O);
    //                     end
    //           endcase
    //           prev_addr = tr_dut.addr;
    //         end
    //       end
    // endtask

  //   function bit compare_write_read_data(bus_ctrl_tran tr_dut, bus_ctrl_tran tr_drv, string name);
  //     bit match;

  //     case (name)
  //       B: begin
  //           tr_dut.exp_data = tr_drv.exp_data;
  //         end
  //       F: begin
  //         end
  //       default: begin
  //                 tr_dut.exp_data = tr_dut.wdata;  // Use the wdata observed by monitor
  //                 //tr_dut.exp_data = tr_drv.wdata;  // Use the wdata captured by driver
  //               end
  //     endcase

  //     match = (tr_dut.rdata === tr_dut.exp_data);
  //     c_type = chk_counter_type'(name);

  //     if (!match) begin
  //       err[c_type]++;
  //       err[T]++;
  //       `uvm_info("SCOREBOARD", $sformatf("MISMATCH %s", tr_dut.c2s_scb()), UVM_MEDIUM)
  //     end else begin
  //       pas[c_type]++;
  //       pas[T]++;
  //       `uvm_info("SCOREBOARD", $sformatf("MATCH %s", tr_dut.c2s_scb()), UVM_MEDIUM)
  //     end

  //   return match;
  // endfunction
  
    // virtual function void report_phase(uvm_phase phase);
    // 	super.report_phase(phase);
	
    // 	num_items = c_type.num();
    // 	for (int i = 0; i < num_items; i++) begin
    //   	c_type = chk_counter_type'(i);
    //   	`uvm_info("SCOREBOARD", $sformatf("Total %s error=%0d pass=%0d",
    //             c_type.name(), err[i], pas[i]), UVM_MEDIUM)
    // 	end
    // 	num_items = p_type.num();
    // 	for (int i = 0; i < num_items; i++) begin
    //   		p_type = prc_counter_type'(i);
    //   		`uvm_info("SCOREBOARD", $sformatf("Total %s processed=%0d",
    //             p_type.name(), prc[i]), UVM_MEDIUM)
    // 	end
    // endfunction


    // This will be called when transactions arrive
    // function void write(bus_ctrl_tran tr);
    //     if (tr.write == 1 && tr.addr[7:4] == 4'hA) begin
    //         passed_count++;
    //         `uvm_info("SCOREBOARD", $sformatf("PASS: addr=0x%2h, data=0x%8h, write=%0b", tr.addr, tr.data, tr.write), UVM_MEDIUM)
    //     end else begin
    //         failed_count++;
    //         `uvm_error("SCOREBOARD", $sformatf("FAIL: addr=0x%2h, data=0x%8h, write=%0b ================", tr.addr, tr.data, tr.write))
    //     end
    // endfunction
    

