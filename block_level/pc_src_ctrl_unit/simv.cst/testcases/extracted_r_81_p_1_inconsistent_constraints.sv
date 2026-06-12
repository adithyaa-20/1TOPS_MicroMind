class c_81_1;
    rand bit[6:0] op_code_ie; // rand_mode = ON 

    constraint valid_opcode_c_this    // (constraint_mode = ON) (PcSrcCtrlUnit_seq_item.sv:17)
    {
       (op_code_ie inside {7'h63, 7'h6f, 7'h67, 7'h0});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (PcSrcCtrlUnit_seq.sv:180)
    {
       (op_code_ie == 7'h10);
    }
endclass

program p_81_1;
    c_81_1 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx1011100x1zxzz10001zx0zzzzzx1zzxxzzxzxzxxxzxxzxzxzxxzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
