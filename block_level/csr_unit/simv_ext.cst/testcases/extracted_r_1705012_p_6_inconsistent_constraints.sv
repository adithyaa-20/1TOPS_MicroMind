class c_1705012_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705012_6;
    c_1705012_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzxzx1x0z1x01011x01000zzzzxxz10xzxxzzzxxzzzxzzzzzxxxzxxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
