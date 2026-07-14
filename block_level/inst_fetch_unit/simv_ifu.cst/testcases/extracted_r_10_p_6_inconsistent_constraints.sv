class c_10_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_10_6;
    c_10_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz1000100zzxz1x10x0x011z0xzxx0xzxzxxxxzxzxzxxxzzzzzxxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
