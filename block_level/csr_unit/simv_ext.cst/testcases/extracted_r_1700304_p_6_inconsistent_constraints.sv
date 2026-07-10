class c_1700304_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700304_6;
    c_1700304_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1001xx1zx1xx11110zxx10xz1zzz1z0zxxzzxxzzxxzzzxxzzxxzzxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
