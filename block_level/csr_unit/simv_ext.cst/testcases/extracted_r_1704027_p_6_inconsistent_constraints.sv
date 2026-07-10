class c_1704027_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704027_6;
    c_1704027_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz10zxx0x1z0zx01xzzx1xz0x0zz10zzzzxzxzxzzzzzxzzxxzzzxxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
