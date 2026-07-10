class c_1703390_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703390_6;
    c_1703390_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x10xz11z0z001zz0xx01z1xx0zx0xzxzzxxzzxzzxxxzxxzzzzxzxxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
