class c_1703460_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703460_6;
    c_1703460_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x11z1zz0xzz11xx0zzx0zx011x1x00xxxxzzzxzxxxxxxzzxzxxzxzxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
