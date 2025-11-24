class bus_ctrl_drv extends uvm_driver #(bus_ctrl_tran);
    `uvm_component_utils(bus_ctrl_drv)

    virtual bus_ctrl_if vif;
    uvm_analysis_port #(bus_ctrl_tran) drv_ap; // Pass driver info to monitor

    function new(string name, uvm_component parent);
        super.new(name, parent);
        drv_ap = new("drv_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual bus_ctrl_if)::get(this,"","vif",vif)) begin  
            `uvm_error("DRIVER","Virtual interface not found in config db")
        end
    endfunction

    task run_phase(uvm_phase phase);
      bus_ctrl_tran tr;

      forever begin
        @(vif.drv_cb);
        seq_item_port.get_next_item(tr);
        drive_transaction(tr);
        seq_item_port.item_done();
      end
   endtask

   task drive_transaction(bus_ctrl_tran tr_drv);
    @(vif.drv_cb);
    vif.drv_cb.reset_n <= 1'b1;
    vif.drv_cb.valid <= 1'b1;
    vif.drv_cb.addr <= tr_drv.addr;
    vif.drv_cb.wdata <= tr_drv.wdata;
    vif.drv_cb.write <= tr_drv.write;

    tr_drv.error = (tr_drv.addr[7:4] == 4'hF) && tr_drv.valid;

    `uvm_info("DRIVER", $sformatf("Drive %s", tr_drv.c2s()), UVM_MEDIUM)

    uvm_config_db#(bus_ctrl_tran):: set(null,"*","tr_drv", tr_drv);
    // Wait for DUT ready
    while (!vif.drv_cb.ready) @(vif.drv_cb);

    tr_drv.ready = vif.drv_cb.ready;

    @(vif.drv_cb);
    vif.drv_cb.valid <=1'b0;
    vif.drv_cb.addr <= 8'h0;
    //vif.drv_cb.addr<= 32'h0; // Comment this out so that wdata data remains during read
    vif.drv_cb.write <= 1'b0;
   endtask
endclass

