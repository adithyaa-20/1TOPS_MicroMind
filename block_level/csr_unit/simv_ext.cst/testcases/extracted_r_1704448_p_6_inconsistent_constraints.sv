class c_1704448_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704448_6;
    c_1704448_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xzxxx111x0x111xz01xxx0zx0x1z01zxzxzzxxzzzxxzzxxzxzxxxxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
