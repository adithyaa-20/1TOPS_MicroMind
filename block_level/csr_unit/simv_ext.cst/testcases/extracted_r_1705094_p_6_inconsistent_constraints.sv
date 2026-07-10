class c_1705094_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705094_6;
    c_1705094_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz01zz10xz01x010z11xxxx1z100xz0xzxxzxxxxzxxxxzzzzxzzxxzxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
