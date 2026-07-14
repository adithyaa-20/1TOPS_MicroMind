class c_156_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_156_5;
    c_156_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzz1zzzxz11x10111zzz00x1z0z01zxzxxzzzxxxzzxzzxzzxzzzxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
