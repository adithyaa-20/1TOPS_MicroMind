class c_1701413_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701413_6;
    c_1701413_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10x11x01z10xx1z01z001zz1zxzx0zxxxzxxxxxzxxxzzzxzxxxzxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
