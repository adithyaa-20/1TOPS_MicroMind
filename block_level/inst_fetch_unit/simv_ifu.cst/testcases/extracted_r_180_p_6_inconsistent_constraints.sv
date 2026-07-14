class c_180_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_180_6;
    c_180_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xz10zzxxz11x1xx11z1001xzx01z11zzzzzzxxxzzzzzxzxzxzxzzzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
