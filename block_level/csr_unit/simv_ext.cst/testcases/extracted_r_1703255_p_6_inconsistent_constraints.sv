class c_1703255_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703255_6;
    c_1703255_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxxx100zxzx000zxzx00x00010xx10zxzxxzxxzzzzzxxxzzxzzzzxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
