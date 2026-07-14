class c_402_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_402_5;
    c_402_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0z10x100zx1zz0zz0z1000zxz01zzxzxxzxxxzxxxxxzxzxxxzxxxzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
