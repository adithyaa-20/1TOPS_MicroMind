class c_1700387_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700387_6;
    c_1700387_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1101110xx0xz10xxx0x1zx0xx0z11zxzzxxxzzxxxzzxzzxzzxxzzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
