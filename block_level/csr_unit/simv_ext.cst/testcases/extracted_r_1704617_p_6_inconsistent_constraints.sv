class c_1704617_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704617_6;
    c_1704617_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0z1x0xxx0zz1xxz10z1x11zxzxx111xxzxxzzxxxzzzzxzzzzzxxxxzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
