class c_1704659_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704659_6;
    c_1704659_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xx0x1xzz0zz1zzz0001x010x11z1zzxxzzxxzxzzzzzxzxzxxzzxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
