class c_374_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_374_5;
    c_374_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z11x0xxx0011001xx0010100x00z01xxxzxxxzxxzzzzzzzxzxzzzzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
