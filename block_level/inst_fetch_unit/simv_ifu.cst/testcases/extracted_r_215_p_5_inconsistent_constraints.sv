class c_215_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_215_5;
    c_215_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0z0z1z10xzzx110x0zz01000x101xzxxzxzzxxxzxxzzxxxzzxzxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
