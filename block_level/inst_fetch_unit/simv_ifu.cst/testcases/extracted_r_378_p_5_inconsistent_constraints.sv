class c_378_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_378_5;
    c_378_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz11x0zx11x0x10x11x1xxzx1zxx11zxxzzxzzxzzxxxxzxzxxzzxzxzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
