class c_1701548_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701548_6;
    c_1701548_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11xx0zz0z11xzx10xx0xx101x10xzxzxzxzxzzzzxzxxxzxzxxxxxxzxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
