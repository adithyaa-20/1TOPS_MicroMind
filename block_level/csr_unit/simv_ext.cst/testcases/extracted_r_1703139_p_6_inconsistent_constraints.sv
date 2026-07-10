class c_1703139_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703139_6;
    c_1703139_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx1xzz0x11zx0zx0zz11zz0x00x0zzzxzxzzzxxxxxxzxzxzxxxxzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
