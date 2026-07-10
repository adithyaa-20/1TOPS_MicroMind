class c_1703361_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703361_6;
    c_1703361_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10xzx011x11x01x1xzxzx0z00x00z0xzxxxxzxxzzxzxzxzxzzxzzzzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
