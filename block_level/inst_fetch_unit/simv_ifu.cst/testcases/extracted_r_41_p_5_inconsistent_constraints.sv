class c_41_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_41_5;
    c_41_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101z11zxx1011xx0010xxxxz0110z1xzxxzxxxzzzxzzxzxxxxzxzzxxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
