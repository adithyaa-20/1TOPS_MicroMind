class c_452_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_452_5;
    c_452_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1zz111x0xxx0xx101xz10101z10zzzxxxzxzxzxzzxzxxzzzxzxzxzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
