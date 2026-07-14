class c_397_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_397_5;
    c_397_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzzz1z0z00x1001zz0xx1z00zzzz10zxzzzxxxzzxxxzxxzzxxxzzzxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
