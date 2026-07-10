class c_1700461_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700461_6;
    c_1700461_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxxx01x1z0xxz0zz0100x10xx0101zxxxxzzzzxxzxzzzxxzzxzzzzzzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
