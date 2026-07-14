class c_365_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_365_5;
    c_365_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zx1zz100zz00z1010xz00z11zz0z0xzzxxxxxzxxzzxxxzxzxxxxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
