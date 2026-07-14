class c_132_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_132_5;
    c_132_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11zx00z0111z1zzz1x0xx011zxxx0zxzzxxxzxzxzzxxzzxzxzzxzzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
