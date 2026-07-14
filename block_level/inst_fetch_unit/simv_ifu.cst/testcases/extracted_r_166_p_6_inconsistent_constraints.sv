class c_166_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_166_6;
    c_166_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1xz1z0x1111x01z0x1xx0000z0xx1zzzxzzzzxxzxxxxxxzxzxxxxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
