class c_174_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_174_6;
    c_174_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz10z101xzzxzz000xxz10111x11xx0zzzzxzzzxxzxzzxzxxxxzxzzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
