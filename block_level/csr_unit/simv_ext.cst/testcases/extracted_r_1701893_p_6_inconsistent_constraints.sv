class c_1701893_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701893_6;
    c_1701893_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0xzx0z0x11x0z1xxxxx0100010zx0zxzzzxxzxxzxzzxxzxxxxxzzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
