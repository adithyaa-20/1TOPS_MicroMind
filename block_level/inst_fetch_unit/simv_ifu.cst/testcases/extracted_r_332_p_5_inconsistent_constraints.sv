class c_332_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_332_5;
    c_332_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x000z01010xzxxzx1x00x11zxz1x111xxzzzxzxxzxzxxzxxzzxxzzxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
