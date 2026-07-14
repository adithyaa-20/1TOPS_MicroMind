class c_27_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_27_5;
    c_27_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x1z0zz11zzz00zz1xxzx0x1x0xx1zxxzxzxzzxxzzzxxxxxzxxzxzxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
