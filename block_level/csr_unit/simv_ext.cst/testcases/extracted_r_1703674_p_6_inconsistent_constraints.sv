class c_1703674_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703674_6;
    c_1703674_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0z111zzzx1xz101011111zxx10z100xxxxzxzxzzzxxxxzzzxxxxzzzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
