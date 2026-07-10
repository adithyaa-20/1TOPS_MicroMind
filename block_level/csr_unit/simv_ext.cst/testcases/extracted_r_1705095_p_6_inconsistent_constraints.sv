class c_1705095_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705095_6;
    c_1705095_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xzz1x1z1111x0x0zx010xx00z10x00zxxxzzzzxzzxzzxzxxzxxxxzzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
