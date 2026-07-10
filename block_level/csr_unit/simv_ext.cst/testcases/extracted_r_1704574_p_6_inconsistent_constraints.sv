class c_1704574_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704574_6;
    c_1704574_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx011x1xzzxx111x1xx1z1zx1x000xzxzxxzxzzxzxxzzxzzxxzzzzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
