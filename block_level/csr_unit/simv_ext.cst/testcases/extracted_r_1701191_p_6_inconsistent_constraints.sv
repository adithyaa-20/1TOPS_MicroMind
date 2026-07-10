class c_1701191_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701191_6;
    c_1701191_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x11zz01010zxz1011xz011xzz01z1zxxzzxxzzxzzzzxzxzxxzxxxzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
