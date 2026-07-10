class c_1704106_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704106_6;
    c_1704106_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx110z0x0000x0xz1z0x100x110x11z0zxxzxzzzzzxxxzzzxzzzzzxxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
