class c_1701176_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701176_6;
    c_1701176_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx01xzx1x01x1x0z0x0zz001xz0x11xxxzxxzxzzxzxzxxxxxxzxzxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
