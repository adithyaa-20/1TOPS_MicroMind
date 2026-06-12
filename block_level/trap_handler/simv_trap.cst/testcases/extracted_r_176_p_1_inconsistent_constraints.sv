class c_176_1;
    rand bit[0:0] illegal_inst; // rand_mode = ON 
    rand bit[0:0] misalign_load; // rand_mode = ON 
    rand bit[0:0] misalign_store; // rand_mode = ON 
    rand bit[0:0] load_fault; // rand_mode = ON 
    rand bit[0:0] store_fault; // rand_mode = ON 
    rand bit[0:0] instruction_access_fault; // rand_mode = ON 
    rand bit[0:0] ecall; // rand_mode = ON 
    rand bit[0:0] ebreak; // rand_mode = ON 
    rand bit[0:0] instruction_address_misalign; // rand_mode = ON 
    rand bit[0:0] irq_external; // rand_mode = ON 
    rand bit[0:0] irq_timer; // rand_mode = ON 
    rand bit[0:0] irq_software; // rand_mode = ON 
    rand bit[11:0] fv_temp_34; // rand_mode = ON 

    constraint c_one_hot_exception_this    // (constraint_mode = ON) (TrapHandler_seq_item.sv:54)
    {
       ((signed'(((((((((((((32'((fv_temp_34[0]))) + (32'((fv_temp_34[1])))) + (32'((fv_temp_34[2])))) + (32'((fv_temp_34[3])))) + (32'((fv_temp_34[4])))) + (32'((fv_temp_34[5])))) + (32'((fv_temp_34[6])))) + (32'((fv_temp_34[7])))) + (32'((fv_temp_34[8])))) + (32'((fv_temp_34[9])))) + (32'((fv_temp_34[10])))) + (32'((fv_temp_34[11])))))) <= 1);
       (fv_temp_34 == ({illegal_inst, misalign_load, misalign_store, load_fault, store_fault, instruction_access_fault, ecall, ebreak, instruction_address_misalign, irq_external, irq_timer, irq_software}));
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (TrapHandler_seq.sv:526)
    {
       (irq_timer == 1'h1);
       (irq_software == 1'h1);
    }
endclass

program p_176_1;
    c_176_1 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101011zxxz10xzzx1z11zxzzx0z0x0x1zxzxxzzxxzzxxxxxxxxxzxxxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
