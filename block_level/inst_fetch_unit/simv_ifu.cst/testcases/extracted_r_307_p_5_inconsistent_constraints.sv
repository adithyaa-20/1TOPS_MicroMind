class c_307_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_307_5;
    c_307_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0011xzxxx1x0zxx00z1zxzz101xz1xzzxxxxxzzzxzxzzxxzzxzzxxxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
