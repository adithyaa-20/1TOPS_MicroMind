class c_1703397_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703397_6;
    c_1703397_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx1z00xz101x01zxzzx0z0101xx0xz1xzxxzzzzzxzxxxxzzzzzxzxzxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
