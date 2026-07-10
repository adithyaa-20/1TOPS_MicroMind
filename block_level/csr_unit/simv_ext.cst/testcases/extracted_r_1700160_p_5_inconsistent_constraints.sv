class c_1700160_5;
    bit[4:0] zimm = 5'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:1074)
    {
       (zimm == 5'h1f);
    }
endclass

program p_1700160_5;
    c_1700160_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x001zz1xzxzx01x1zx1x1zxxzxxzz1zzxxxxxxzxzxzxxxzzxzzxzzzxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
