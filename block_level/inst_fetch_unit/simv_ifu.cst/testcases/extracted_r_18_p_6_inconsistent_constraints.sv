class c_18_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_18_6;
    c_18_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10011xx0111zxxxx0xzx1110z1xz0xxzxzxzxxxxzzxxxxxxxzzxxzxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
