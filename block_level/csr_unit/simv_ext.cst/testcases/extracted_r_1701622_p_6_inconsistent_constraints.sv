class c_1701622_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701622_6;
    c_1701622_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x01zxxxz10z001z1000z10z1zx1x01xzzxzxzzxxxzzzxxzzxxxzzxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
