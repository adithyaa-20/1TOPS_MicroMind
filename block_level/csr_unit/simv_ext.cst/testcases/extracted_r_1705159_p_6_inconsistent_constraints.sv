class c_1705159_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705159_6;
    c_1705159_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101xzzxx0xz1xxxxx0x1zz0xzz10x1xzzzxxxzxzzxxxxxzzxxxzxzzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
