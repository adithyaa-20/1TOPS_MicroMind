class c_64_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_64_6;
    c_64_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0100z10z00z0xzz001x1zxx1zzzz0xxxxzzzzxzxxzxzxzzzxzxxxxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
