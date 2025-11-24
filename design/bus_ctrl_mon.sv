// Only driver and monitor have virtual interfaces (The rest dont talk to dut)
class bus_ctrl_mon extends uvm_component;
   `uvm_component_utils(bus_ctrl_mon)

   // Analysis implementation to receive transactions
   virtual bus_ctrl_if vif;
   uvm_analysis_port #(bus_ctrl_tran) mon_ap;  // Lab 12

    function new(string name, uvm_component parent);
        super.new(name, parent);
        mon_ap = new("mon_ap", this); 
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual bus_ctrl_if)::get(this,"","vif", vif)) begin
            `uvm_error("MONITOR", "Virtual interface not found in config db")
        end
    endfunction

    task run_phase(uvm_phase phase);
        bus_ctrl_tran tr_drv;
        bus_ctrl_tran tr_dut;

        @(posedge vif.reset_n);
        forever begin
            @(posedge vif.mon_cb.ready);

            // Create and populate transaction
            tr_drv = bus_ctrl_tran::type_id::create("tr_drv");
            tr_dut = bus_ctrl_tran::type_id::create("tr_dut");
            tr_dut.reset_n = vif.reset_n;
            tr_dut.addr = vif.addr;
            tr_dut.wdata = vif.wdata;
            tr_dut.rdata = vif.rdata;
            tr_dut.write = vif.write;
            tr_dut.valid = vif.valid;
            tr_dut.ready = vif.ready;

            if(!uvm_config_db#(bus_ctrl_tran)::get(null,"","tr_drv", tr_drv)) begin
                `uvm_warning("MONITOR", "Unable to retrieve tr_drv from bus_drv")
            end
            `uvm_info("MONITOR", $sformatf("Observe %s", tr_drv.c2s()), UVM_HIGH)

            tr_dut.error = tr_drv.error;
            tr_dut.seq_count = tr_drv.seq_count;
            tr_dut.seq_index = tr_drv.seq_index;
            tr_dut.seq_type = tr_drv.seq_type;
            tr_dut.seq_type_int = tr_drv.seq_type_int;
            tr_dut.seq_dir = tr_drv.seq_dir;
            tr_dut.seq_dir_int = tr_drv.seq_int;

            `uvm_info("MONITOR", $sformatf("Observe %s", tr_dut.c2s()), UVM_MEDIUM)

            mon_ap.write(tr_drv);
            mon_ap.write(tr_dut);
        end
    endtask
endclass