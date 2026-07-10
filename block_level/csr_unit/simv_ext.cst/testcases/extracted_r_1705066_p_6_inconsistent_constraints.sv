class c_1705066_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705066_6;
    c_1705066_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xx1z1zzx0x1x1111zzxz1x10zxzxzzxzxzzzxxxxzxxzzzzxzzxxzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
