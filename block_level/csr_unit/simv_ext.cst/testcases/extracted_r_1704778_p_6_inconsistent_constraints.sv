class c_1704778_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704778_6;
    c_1704778_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10100z0x0xx1xz0x1x11zx0101zz0z1zzxxxxxzxzxzxzzzzxxxxxxxxxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
