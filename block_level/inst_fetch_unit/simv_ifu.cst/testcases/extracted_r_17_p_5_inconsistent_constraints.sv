class c_17_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_17_5;
    c_17_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxxxxx01z0001x011xzzxxzxx1xxz0zzzxxzzxxzzxxxxxxzxxzxxzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
