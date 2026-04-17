class c_131_8;
    bit[6:0] fn3_opc_5_ = 7'h67;
    int f3 = 1;
    rand bit[6:0] cu_op_code; // rand_mode = ON 
    rand bit[2:0] cu_fn_3; // rand_mode = ON 

    constraint c_jalr_fn3_this    // (constraint_mode = ON) (ControlUnit_seq_item.sv:215)
    {
       (cu_op_code == 7'h67) -> (cu_fn_3 == 3'h0);
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (ControlUnit_seq.sv:701)
    {
       (cu_op_code == fn3_opc_5_);
       (cu_fn_3 == (f3[2:0]));
    }
endclass

program p_131_8;
    c_131_8 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xz1xz010x10z00zx0x10z111z1000zzxxzxxzzxzzzzzxxzxzxxxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
