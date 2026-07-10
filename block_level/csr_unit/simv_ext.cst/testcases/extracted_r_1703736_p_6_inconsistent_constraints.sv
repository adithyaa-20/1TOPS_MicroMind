class c_1703736_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703736_6;
    c_1703736_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0xz001xx01z0x010zz11xz10110xxzzzxxxxzzzxxzzxxzzzzzzxxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
