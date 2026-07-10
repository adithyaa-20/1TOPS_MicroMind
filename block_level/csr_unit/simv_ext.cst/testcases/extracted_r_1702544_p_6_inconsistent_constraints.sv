class c_1702544_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702544_6;
    c_1702544_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx1zx1100101x1011zz01xx0zz0z01zzzzxxzxzzzxzxzxxxxzxzxzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
