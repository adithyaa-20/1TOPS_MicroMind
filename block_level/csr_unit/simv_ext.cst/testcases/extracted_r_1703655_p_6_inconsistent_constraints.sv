class c_1703655_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703655_6;
    c_1703655_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z11xxzz0zzz01z00111110xxzxxzx0zzxxxxzzzzzzzxxzzzzxxxzxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
