class c_94_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_94_5;
    c_94_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx1z000z1zxx0z10zx1zzz100x011xzzzxzxxxxxxxzxzxxzxxzxzzzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
