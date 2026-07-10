class c_1700886_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700886_6;
    c_1700886_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzx1zxx00xxx11x1zz11z0xx0zxzx1xxxxzxzxzzzzxzzxxxxzzzxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
