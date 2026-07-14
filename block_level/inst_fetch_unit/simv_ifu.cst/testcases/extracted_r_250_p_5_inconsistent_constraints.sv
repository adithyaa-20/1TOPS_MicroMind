class c_250_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_250_5;
    c_250_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x1z10xxx001xxz0xzxz01z111z011xzxzxxzxzxzxxxzxzzxxzzzxzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
