class c_1701473_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701473_6;
    c_1701473_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0xz1xxz001zx1110x0z000110z01zzxxxxxxzzxzzzxxxxzzxxxzxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
