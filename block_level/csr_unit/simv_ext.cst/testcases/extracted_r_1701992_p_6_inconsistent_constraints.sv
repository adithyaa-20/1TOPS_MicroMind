class c_1701992_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701992_6;
    c_1701992_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z01zzxzx111z1xx0zz0zzx1xxxxzx1zxzzxxxzzzxxxxzxxxxzzzxzzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
