class c_279_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_279_5;
    c_279_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx001xxx01zz11z01z111x1xzx100zzxxxxxzxzzxxzxzzzzzxzxxxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
