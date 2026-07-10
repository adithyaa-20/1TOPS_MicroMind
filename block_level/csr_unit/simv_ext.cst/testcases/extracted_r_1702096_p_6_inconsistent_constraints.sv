class c_1702096_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702096_6;
    c_1702096_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x0100x11zzzxz1zxx0z1zz00xz001xzzzzxzxxzzxzxxzxzzzzxzxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
