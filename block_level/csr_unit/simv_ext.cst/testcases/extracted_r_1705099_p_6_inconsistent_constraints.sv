class c_1705099_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705099_6;
    c_1705099_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz11z1zz11xxx100z0x010x1x011zxzzzxzzzzxxxxzzzxxzzzzxzzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
