class c_1701311_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701311_6;
    c_1701311_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zx1z0xxzx1z0z1x00zx0z00z1x1x1zzzzxxzzxzxzzxxxzzzzzzzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
