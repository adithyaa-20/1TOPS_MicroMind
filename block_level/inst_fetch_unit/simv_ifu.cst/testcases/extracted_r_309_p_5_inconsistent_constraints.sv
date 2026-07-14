class c_309_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_309_5;
    c_309_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1z11xxz1z111011x00xxzxx0x1z10zxzxzzzxxzxxxxxxxxxxzxzzzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
