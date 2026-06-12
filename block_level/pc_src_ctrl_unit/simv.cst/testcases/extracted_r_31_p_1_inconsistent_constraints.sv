class c_31_1;
    rand bit[6:0] op_code_ie; // rand_mode = ON 

    constraint valid_opcode_c_this    // (constraint_mode = ON) (PcSrcCtrlUnit_seq_item.sv:17)
    {
       (op_code_ie inside {7'h63, 7'h6f, 7'h67, 7'h0});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (PcSrcCtrlUnit_seq.sv:216)
    {
       (op_code_ie == 7'h33);
    }
endclass

program p_31_1;
    c_31_1 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10z000z10z0zxz1x1x0x00x1z001x0xxxzxxxxzxzxzxxzzzzxxzxzxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
