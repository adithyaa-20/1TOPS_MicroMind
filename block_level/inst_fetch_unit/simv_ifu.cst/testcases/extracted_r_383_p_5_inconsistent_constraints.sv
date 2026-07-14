class c_383_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_383_5;
    c_383_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz1xz10100x0zx0zzz0x10110zxz01zzzxzzzxxzzzzzxzzxzxzxzxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
