class c_1701852_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701852_6;
    c_1701852_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1xz0xzzx10xzx0xx0x00z101xz1zxxzxzzzxxzzzxxzxzzxzxxzxzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
