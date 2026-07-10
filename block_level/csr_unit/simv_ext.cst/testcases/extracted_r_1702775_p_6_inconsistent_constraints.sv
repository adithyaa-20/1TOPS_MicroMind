class c_1702775_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702775_6;
    c_1702775_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx010xxzz010x010zx0z0zx11zx11zxxxzxzxxxxzxxzzxzzzxzzxxzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
