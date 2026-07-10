class c_1701270_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701270_6;
    c_1701270_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1z1zz000z10zx101zzzxx0z1z01xxxxzxzzzxxxxxzzxxzzzxxzxxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
