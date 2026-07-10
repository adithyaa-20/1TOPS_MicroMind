class c_1704114_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704114_6;
    c_1704114_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11xz11xx1x110xx0z1xxx1xx1111z0xxxxzxxzzzzzxzzzzzxzxxzzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
