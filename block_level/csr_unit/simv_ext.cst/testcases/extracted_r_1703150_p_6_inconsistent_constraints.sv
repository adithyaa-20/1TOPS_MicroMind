class c_1703150_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703150_6;
    c_1703150_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzxxx1xxz1z10zx1z10x1z10z01x11zxzxxxxzzxzzxzxxzzxxxxzzzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
