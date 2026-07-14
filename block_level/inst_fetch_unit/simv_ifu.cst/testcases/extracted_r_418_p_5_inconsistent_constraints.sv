class c_418_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_418_5;
    c_418_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zx000xxx10x011010x0xx10101xzx0zxxxzxzxzxxzxzxxxzzzzxxxzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
