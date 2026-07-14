class c_64_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_64_5;
    c_64_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00zx0z01xx00100zzzxxz1zzz0x101zzzxzxxzzxxzxxxzzxzxzzzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
