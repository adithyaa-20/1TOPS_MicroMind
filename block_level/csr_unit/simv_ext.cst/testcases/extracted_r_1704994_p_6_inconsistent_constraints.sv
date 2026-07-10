class c_1704994_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704994_6;
    c_1704994_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110xx0zzxz0z1110z00zxzzxz0x01000xxzxxzzzzzxzzzzxzxxxxzzxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
