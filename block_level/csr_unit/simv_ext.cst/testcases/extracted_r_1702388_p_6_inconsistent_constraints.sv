class c_1702388_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702388_6;
    c_1702388_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx001x0x00x10z1xxzx111z10101xx1xzzzxzxxzxxzxxzxxzxzxzzzzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
