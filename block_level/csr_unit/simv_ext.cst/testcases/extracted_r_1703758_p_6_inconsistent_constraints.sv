class c_1703758_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703758_6;
    c_1703758_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zx1x0x0xzz0x1x0zz1x1z1zxzx0z1xxzzxxxxxxxzxzxzxxzxzzxzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
