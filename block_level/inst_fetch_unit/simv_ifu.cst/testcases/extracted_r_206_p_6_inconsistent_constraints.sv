class c_206_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_206_6;
    c_206_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z001x101z0x010011zzxz0zz1zzz0001zzzzxzzxzxzzxzxzzxxzxxzxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
