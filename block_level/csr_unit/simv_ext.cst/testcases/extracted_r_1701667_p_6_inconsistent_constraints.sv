class c_1701667_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701667_6;
    c_1701667_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz10x011zz0x0z1xzx0xx0xz0x11zx0zxzxxxxxxxxzzxxzxxzzxxxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
