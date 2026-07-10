class c_1702576_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702576_6;
    c_1702576_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzz0101z10z0x1zxzxx111xz10z00zzxzxxzxxzxxxxxxzzxzxxzzxzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
