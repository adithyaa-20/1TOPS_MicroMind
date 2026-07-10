class c_1702035_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702035_6;
    c_1702035_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zx0xx1x0z1xz0zz10z0x011x01zxxzzxxxxzxzxxxzzxxxzxzzzxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
