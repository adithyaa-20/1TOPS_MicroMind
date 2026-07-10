class c_1704411_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704411_6;
    c_1704411_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xx0zx0x0xzxzxx100xx1z10zzxzxzxzzzxxzxzzzxxxxxxxxxzxzxxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
