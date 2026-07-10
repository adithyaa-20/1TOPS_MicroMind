class c_1702195_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702195_6;
    c_1702195_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzz10z001z0z110x0zxx01xx1x010zxzxxzzzxxzzxzxxxzzzzzxxxzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
