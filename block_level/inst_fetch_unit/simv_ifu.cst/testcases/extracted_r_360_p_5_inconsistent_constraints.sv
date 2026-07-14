class c_360_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_360_5;
    c_360_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10x1z001z0x001111xzx1z11zz1zxxxxxxzxzxxxzxzzxxxxxxzxxxzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
