class c_354_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_354_5;
    c_354_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz111x101010x0001xzz1z1x10x1zx0xzzzxzxxzxxxzzxzxxzzzxxzxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
