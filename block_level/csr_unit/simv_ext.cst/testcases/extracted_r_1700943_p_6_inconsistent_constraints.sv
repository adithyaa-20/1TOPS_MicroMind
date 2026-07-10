class c_1700943_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700943_6;
    c_1700943_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zxzx1xz10z10zxzx11xxz0x1z1z1xxzzxxxzxzxzzzxxzzzxxxzxxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
