class c_1704206_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704206_6;
    c_1704206_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10101zz100001zxzx1xz0xzx01x1z1z0xzxxxxzxxzzzxxzxxzzxxzzxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
