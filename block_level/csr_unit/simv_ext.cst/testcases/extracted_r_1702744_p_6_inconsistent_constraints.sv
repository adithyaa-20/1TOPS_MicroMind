class c_1702744_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702744_6;
    c_1702744_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx1x0x000z1xxzz100z1z0zxxxz0xxxxxzxzxxxzxxzxzxzxxzxxxxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
