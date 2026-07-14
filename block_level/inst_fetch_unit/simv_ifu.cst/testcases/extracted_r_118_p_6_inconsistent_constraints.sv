class c_118_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_118_6;
    c_118_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx1z1xx0xx110z100z11z1z0zzxx00zzxzxxzxzxzxxzzxxzxzxzxxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
