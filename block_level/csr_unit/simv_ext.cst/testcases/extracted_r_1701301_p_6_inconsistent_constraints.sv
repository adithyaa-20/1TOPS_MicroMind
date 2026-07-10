class c_1701301_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701301_6;
    c_1701301_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx10xz01zx1z1z1xz0z0z10z0xxzz01xzzxxzxxzxzxzzzzzxxzzxzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
