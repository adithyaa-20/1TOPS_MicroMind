class c_1700197_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700197_6;
    c_1700197_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zxxz1zz1zzx0010xzx1xzzx0xzz0zxzxzxzxzzxxxxzxzxxxxzzxzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
