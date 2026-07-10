class c_1700183_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700183_6;
    c_1700183_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0zxz001zx0zz1z101xzx1xz1z01xzzxxxxxzzxxzxxxxzxzxxzzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
