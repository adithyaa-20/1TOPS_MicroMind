class c_1700677_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700677_6;
    c_1700677_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1z10xx0x11zxzz0x010zzzz000xz1zzzzxzxzzzzxzxxxzxxxxxzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
