class c_1701833_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701833_6;
    c_1701833_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxx100x1z101x01z1xx1xz1xzzzx11zzzzzxxzxzxxxxxzxxzzxxxzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
