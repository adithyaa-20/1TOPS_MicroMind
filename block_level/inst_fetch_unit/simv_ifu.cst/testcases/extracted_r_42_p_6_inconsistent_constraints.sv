class c_42_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_42_6;
    c_42_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x10xz0zx1xx0xxz0xxzxx1x11z011xzzzzxzzzxxxzzzxxxxzzxxzxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
