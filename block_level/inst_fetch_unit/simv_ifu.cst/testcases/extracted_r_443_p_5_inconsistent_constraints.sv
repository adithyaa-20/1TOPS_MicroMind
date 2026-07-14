class c_443_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_443_5;
    c_443_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx0z11z0zx01001xx0zzxxx0x1x0zzzzzzxzxzxzzzzzzxxxxxxxzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
