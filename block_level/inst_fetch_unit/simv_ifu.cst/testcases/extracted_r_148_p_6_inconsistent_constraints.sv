class c_148_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_148_6;
    c_148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1010z10xxxzzz1xz0z1xxxxxx1xz0xzxxxzxxzxxzzxzxxxzzzxxzzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
