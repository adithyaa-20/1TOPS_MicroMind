class c_1702582_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702582_6;
    c_1702582_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10zzx1zx11zzz1xzz0zzx1z111xx0x1zxzzxzxzzzzxzxzzzxzxxzxxzxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
