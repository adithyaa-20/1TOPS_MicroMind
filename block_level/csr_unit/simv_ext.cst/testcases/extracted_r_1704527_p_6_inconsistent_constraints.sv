class c_1704527_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704527_6;
    c_1704527_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z1zzzz1z0x001x0xz00z0zxz11001zzxzxxzxxxxzzxxzzxzxxzxzzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
