class c_1704694_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704694_6;
    c_1704694_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x11zz0101100zxx1z1x1x1z01zzzx1xzxzzzxxxxxxxxzxxzzzzxxzzzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
