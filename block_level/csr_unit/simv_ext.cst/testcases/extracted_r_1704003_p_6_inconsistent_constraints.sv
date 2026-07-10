class c_1704003_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704003_6;
    c_1704003_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z1z1z00xxz1z0xx1z0z0xzx1100z01xzzxxzzzzxzxxxxxxxxxxxzzzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
