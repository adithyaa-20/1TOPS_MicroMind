class c_1702402_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702402_6;
    c_1702402_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z010z00010x1zz011zzx011xxzx1zxzxxxxxzxzxxxzxzxzzzxzzxxzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
