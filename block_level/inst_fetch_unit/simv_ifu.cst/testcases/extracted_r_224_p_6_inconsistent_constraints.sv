class c_224_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_224_6;
    c_224_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz011z1zzzx0zxxxz1z10xxz110x10x0zxxzxzxzxzzxzxxzxxzxxxzzxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
