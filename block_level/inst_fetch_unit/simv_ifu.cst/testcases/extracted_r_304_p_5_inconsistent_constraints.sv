class c_304_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_304_5;
    c_304_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xz101x01zz1z000111101x10z0z1xzxxzxzxzzxzzxzxzzzxxxzzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
