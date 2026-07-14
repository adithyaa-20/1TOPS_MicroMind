class c_438_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_438_5;
    c_438_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz11x0xxxz0xx01z10xz1z10zxzxx00xxxzxzxxzzxxzxxxxxxxzxxzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
