class c_1702085_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702085_6;
    c_1702085_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xx0000zx00z01z1z01z0z0xz100x11xzzzxzxxzxzzxzxzxxzxxzxzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
