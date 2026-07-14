class c_112_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_112_6;
    c_112_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxx1x10xzzx11zxx0xx10zxxzz101zzzxzzzxxxzzzxxxzxxxzxzzxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
