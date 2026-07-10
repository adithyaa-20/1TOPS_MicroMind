class c_1701899_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701899_6;
    c_1701899_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xzxzz1x1010z0z11xz0z0x0x1zz0xzzxzzzxxxzxzxxxzxxxxzzzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
