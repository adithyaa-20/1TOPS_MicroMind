class c_1702418_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702418_6;
    c_1702418_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx0z0z01zxx0z1xx1z0z0x11z0x10zxxzxxxxzxzzxzzzzxxzxxzxzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
