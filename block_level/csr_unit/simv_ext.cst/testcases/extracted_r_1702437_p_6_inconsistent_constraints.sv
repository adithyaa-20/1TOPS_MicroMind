class c_1702437_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702437_6;
    c_1702437_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx000zxzx1xz1xx0x11zx0x1x0zx11xzzxzzxzxzzzzzzzxzxxzzzxxxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
