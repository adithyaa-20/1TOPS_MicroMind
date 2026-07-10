class c_1704748_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704748_6;
    c_1704748_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z01zz1001zz00zx10101xzz110100xzzxxxxzxxzzzzzxxxzzzxxxxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
