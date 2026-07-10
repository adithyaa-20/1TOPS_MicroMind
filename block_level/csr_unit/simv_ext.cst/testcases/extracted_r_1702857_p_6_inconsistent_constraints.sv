class c_1702857_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702857_6;
    c_1702857_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0x11xx0xxz011zz1xzxxx1z0zx0zxxxxxxxxxxzxzxzzxzxxzxzzzzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
