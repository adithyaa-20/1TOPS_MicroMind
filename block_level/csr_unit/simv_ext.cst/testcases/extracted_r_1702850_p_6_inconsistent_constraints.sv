class c_1702850_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702850_6;
    c_1702850_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzx1xzz1z11xx1x01z11zx1x011z01xxzxxxxxzzzzzzzzzxxzxzzxxxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
