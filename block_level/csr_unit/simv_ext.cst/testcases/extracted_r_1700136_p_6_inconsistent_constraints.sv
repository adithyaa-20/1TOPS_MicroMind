class c_1700136_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700136_6;
    c_1700136_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10100zx0x1x01xz111z1011x01xx0x0xzxxxxxzzzxxzxxzxxzxzxzxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
