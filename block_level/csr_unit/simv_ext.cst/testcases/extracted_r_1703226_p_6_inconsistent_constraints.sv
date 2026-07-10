class c_1703226_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703226_6;
    c_1703226_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000z011zx01x1zxz10z0z1110z0x0z1zxzzxxzzxxxzxxxzzxxzxxxxzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
