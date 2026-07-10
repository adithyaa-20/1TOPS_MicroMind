class c_1702603_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702603_6;
    c_1702603_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0xxx01x1xzx1z0101zz01x001x11x0zzzzxzzzxzxzzzxxzxzzzxxzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
