class c_72_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_72_6;
    c_72_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz100111zx01z0z0010xx0z10xzxz00xxxxzzzxzxxxxzxzzzxxxzzzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
