class c_1701959_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701959_6;
    c_1701959_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011z1x101xxz1xz10z00zz1x1zzzzxxzzxzzxxxxzzxxxzxxzzxxzzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
