class c_1704828_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704828_6;
    c_1704828_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx1z0zxz0011000xz1z1xz0z1z1z00xzzzxxxzzxxzzzxxzzxzxxxxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
