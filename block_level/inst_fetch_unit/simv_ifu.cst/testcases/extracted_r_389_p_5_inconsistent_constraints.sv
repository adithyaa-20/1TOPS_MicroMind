class c_389_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_389_5;
    c_389_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1x0zxxz0zz0z0xx10xxx1xzxzx1zzxzzxzxxzzzxzxzxxxxxxzxxzzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
