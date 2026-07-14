class c_165_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_165_5;
    c_165_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zz11zxx0z00x1z01zx0110x1zzxxzxxzxzzzxxzxxzxxzzxxxzzzxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
