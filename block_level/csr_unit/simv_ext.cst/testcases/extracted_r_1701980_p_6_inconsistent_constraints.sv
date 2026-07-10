class c_1701980_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701980_6;
    c_1701980_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzxz0zz00zx1zz1z1110x01x011zz1xzzxzxxxxxxzzzzxxxxzxxzxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
