class c_1705131_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705131_6;
    c_1705131_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xxx0z1zx100xxx1x1010xzz111z1zzzzxxxxxxzzxzzxxzxxzxxxxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
