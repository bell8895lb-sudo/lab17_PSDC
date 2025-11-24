covergroup bus_covergroup with function sample(bus_ctrl_tran tr);
        option.per_instance = 1;
        option.comment = "THIS IS MY BUS_CG COVERAGE";
        
        addr_cp: coverpoint tr.addr {
	        option.comment = "THIS IS MY BUS_CG:ADDR_CP COVERAGE";
            bins memory_low = {[0:127]};
            bins memory_high = {[128:159]};
            bins control_register = {[160:175]};
            bins status_register = {[176:191]};
            bins reserved_space = {[192:255]};
            // bins memory_low[128] = {[0:127]};
            // bins memory_high[32] = {[128:159]};
        }
        wr_cp: coverpoint {tr.write, tr.valid} {
            option.comment = "THIS IS MY BUS_CG:WR_CP COVERAGE";
            bins valid_w    = {2'b1_1};
            bins valid_r    = {2'b0_1};
            bins invalid_wr = {2'b0_0, 2'b1_0};
        }

        wdata_cp: coverpoint tr.wdata {
            option.comment = "THIS IS MY BUS_CG:WDATA_CP COVERAGE";
            bins zero_data  = {0};
            bins small_data = {[1:1000]};
            bins large_data = {[1001:32'hFFFF_FFFF]};
        }

        reset_cp: coverpoint tr.reset_n {
            option.comment = "THIS IS MY BUS_CG:RESET_CP COVERAGE";
            bins reset_n_asserted  = {0};
            bins reset_n_deasserted = {1};
        }

        protocol_cp: coverpoint {tr.valid, tr.ready} {
            option.comment = "THIS IS MY BUS_CG:PROTOCOL_CP COVERAGE";
            bins valid_ready    = {2'b11};
            bins valid_no_ready = {2'b10};
            bins idle           = {2'b00};
            bins ready_no_valid = {2'b01};
        }

        error_cp: coverpoint tr.error {
            option.comment = "THIS IS MY BUS_CG:ERROR_CP COVERAGE";
            bins no_error = {0};
            bins has_error = {1};
        }
        
        stype_cp: coverpoint tr.seq_type_int {
            option.comment = "THIS IS MY BUS_CG:STYPE_CP COVERAGE";
            bins normal     = {2'b00};
            bins high_prio  = {2'b01};
            bins low_prio   = {2'b10};
        }

        sdir_cp: coverpoint tr.seq_dir_int {
            option.comment = "THIS IS MY BUS_CG:SDIR_CP COVERAGE";
            bins w     = {1};
            bins r     = {0};
        }
        error_x_addr: cross error_cp, addr_cp {
            option.comment = "THIS IS MY BUS_CG:ERROR_X_ADDR_CP COVERAGE";
        }
        wr_x_addr: cross wr_cp, addr_cp {
            option.comment = "THIS IS MY BUS_CG:WR_X_ADDR_CP COVERAGE";
        }
        sdir_x_stype: cross sdir_cp, stype_cp {
            option.comment = "THIS IS MY BUS_CG:SDIR_X_STYPE_CP COVERAGE";
        }
endgroup

class bus_ctrl_cov extends uvm_subscriber#(bus_ctrl_tran);
    `uvm_component_utils(bus_ctrl_cov)
    
    bus_covergroup bus_cg;
    bus_ctrl_tran tr;
    function new(string name, uvm_component parent);
        super.new(name, parent);
        bus_cg = new();
	    bus_cg.set_inst_name($sformatf("%s\ (bus_cg\)", get_full_name()));
        // `uvm_info("COVERAGE", $sformatf("Instance:%s, Full Instance:%s, Class:%s", get_name(), get_full_name(), get_type_name()), UVM_MEDIUM)
    endfunction
    
    // This will be called when transactions arrive
    function void write(bus_ctrl_tran t);
        tr = t;
        `uvm_info("COVERAGE", $sformatf("Analyze %s", tr.c2s_seq()), UVM_HIGH)
        bus_cg.sample(tr);
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COVERAGE", $sformatf("Coverage bus_cg      : %.2f%%", bus_cg.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage bus_cg inst : %.2f%%", bus_cg.get_inst_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage addr_cp     : %.2f%%", bus_cg.addr_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage wr_cp       : %.2f%%", bus_cg.wr_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage wdata_cp    : %.2f%%", bus_cg.wdata_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage reset_cp    : %.2f%%", bus_cg.reset_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage protocol_cp : %.2f%%", bus_cg.protocol_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage error_cp    : %.2f%%", bus_cg.error_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage stype_cp    : %.2f%%", bus_cg.stype_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage sdir_cp     : %.2f%%", bus_cg.sdir_cp.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage error_x_addr: %.2f%%", bus_cg.error_x_addr.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage wr_x_addr   : %.2f%%", bus_cg.wr_x_addr.get_coverage()), UVM_NONE)
        `uvm_info("COVERAGE", $sformatf("Coverage sdir_x_type : %.2f%%", bus_cg.sdir_x_stype.get_coverage()), UVM_NONE)
    endfunction
endclass
