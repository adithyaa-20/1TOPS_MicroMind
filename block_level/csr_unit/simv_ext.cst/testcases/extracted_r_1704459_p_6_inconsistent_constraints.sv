class c_1704459_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704459_6;
    c_1704459_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zz11z10xzz0010xxx1z10xzz1x011xzxzzxxxxzxzxxzxxzzzzzxzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
