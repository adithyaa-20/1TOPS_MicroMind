class c_13_8;
    bit[6:0] all_opc_10_ = 7'h73;
    rand bit[6:0] cu_op_code; // rand_mode = ON 

    constraint c_valid_opcode_this    // (constraint_mode = ON) (ControlUnit_seq_item.sv:193)
    {
       (cu_op_code inside {7'h33, 7'h13, 7'h3, 7'h23, 7'h63, 7'h6f, 7'h67, 7'h37, 7'h17, 7'hf});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (ControlUnit_seq.sv:1152)
    {
       (cu_op_code == all_opc_10_);
    }
endclass

program p_13_8;
    c_13_8 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10zxx1zxzzz00zzxxzxx111z0zx011zzxxxzxxzzxxzxxzzxxxzxxzzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
