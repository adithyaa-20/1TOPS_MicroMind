class c_1703918_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703918_6;
    c_1703918_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zx11z10x01xzz01100z0x100000z0zxzzzxxxzxxxzxxzxxzxxxzxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
