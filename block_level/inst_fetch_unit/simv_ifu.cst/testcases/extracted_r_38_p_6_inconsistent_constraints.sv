class c_38_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_38_6;
    c_38_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z00x0zx01x1zz0zz0x000zxx01zxx0zzxzzxxzzzxxxxxzxxxzzzxxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
