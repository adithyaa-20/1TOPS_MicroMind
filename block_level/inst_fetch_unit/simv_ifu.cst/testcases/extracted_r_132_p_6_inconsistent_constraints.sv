class c_132_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_132_6;
    c_132_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x1zz01x1x1x1z11000x100x10zxxxzzxzzzxxzxxxzzzxzxxzxzxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
