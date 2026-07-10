class c_1704746_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704746_6;
    c_1704746_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x11011zzzzx101xxx1z10z1x0z001zzzxxxxzxzzxzzzxzxxzzzzxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
