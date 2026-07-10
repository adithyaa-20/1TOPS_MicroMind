class c_1700146_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700146_6;
    c_1700146_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xzx1z0z0z10xz1xz10100zxz1x100xzzxxxzxxxxzxzxzxxxxxxxzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
