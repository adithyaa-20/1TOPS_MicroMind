class c_1702179_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702179_6;
    c_1702179_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z001x10xz1z10z0x011x11xz10100x0xxxxzzxzxzxxzxxxxzxzzxxzxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
