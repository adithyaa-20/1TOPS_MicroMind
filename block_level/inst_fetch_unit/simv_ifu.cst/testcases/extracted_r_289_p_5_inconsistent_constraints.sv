class c_289_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_289_5;
    c_289_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x11zz0x1z1x1x11000x11zx11x0z01zxxzxzxxxzzxzzxxzzzzzzxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
