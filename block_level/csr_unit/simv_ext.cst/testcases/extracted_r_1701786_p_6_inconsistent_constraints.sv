class c_1701786_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701786_6;
    c_1701786_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1x0011z0010011zxxz001000z0z01xzzzxxzzxzxzzzxxxzzxxxzzzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
