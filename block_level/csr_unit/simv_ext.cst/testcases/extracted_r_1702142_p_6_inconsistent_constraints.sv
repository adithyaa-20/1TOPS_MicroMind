class c_1702142_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702142_6;
    c_1702142_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1z1x0zz11xxx00z0x0x10z11xxz00zzzzxzxxxzxzxxxxzzzxzxzzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
