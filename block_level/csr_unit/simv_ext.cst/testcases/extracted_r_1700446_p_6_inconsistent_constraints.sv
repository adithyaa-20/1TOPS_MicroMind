class c_1700446_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700446_6;
    c_1700446_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z01zxx0zz1x0xz10011zx1z1x1x0xxxzzxzxxzzzxxzzzzzxxzzxzxxxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
