class c_99_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_99_5;
    c_99_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zz01110xz1xx1z100x0x10z11x111zxxxzzzxxzzxzxxzxxxxxxxxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
