class c_1701275_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701275_6;
    c_1701275_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010zx11z1zzx10z1z0001x1z1xx0x0zzxzzxzxzxxxzxxzxxxxzzxxxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
