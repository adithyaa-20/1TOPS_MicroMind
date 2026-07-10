class c_1704487_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704487_6;
    c_1704487_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x01zx1xzzz0101101x1xx1xx0z1x11xxzzxxzzxxxzxzxzzzxxzxzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
