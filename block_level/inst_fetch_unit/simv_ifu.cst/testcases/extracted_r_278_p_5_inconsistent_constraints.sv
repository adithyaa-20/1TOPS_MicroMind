class c_278_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_278_5;
    c_278_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z1zx0110z1z01zz01z0zxxzx01011zzxxxzzzzxxzzzzzzzzzzzzxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
