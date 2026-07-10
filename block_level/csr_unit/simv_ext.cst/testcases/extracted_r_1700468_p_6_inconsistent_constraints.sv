class c_1700468_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700468_6;
    c_1700468_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10x1101000zxxz00zxz1x11zzxz0001xxxzzxxzzxzxxxxzxxzxzxzxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
