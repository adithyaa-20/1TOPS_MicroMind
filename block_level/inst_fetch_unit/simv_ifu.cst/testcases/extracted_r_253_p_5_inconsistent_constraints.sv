class c_253_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_253_5;
    c_253_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0x01zz0zxxx00zz0x11zxx10x01zzxxzzzzxxxzxzxxxxzxzxzzxzzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
