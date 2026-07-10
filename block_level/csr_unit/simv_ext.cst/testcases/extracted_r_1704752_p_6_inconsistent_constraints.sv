class c_1704752_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704752_6;
    c_1704752_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxz1x0z111z10z000z11xxzx0x11zz1xzxxzzzzzzzxzxzzxxxxzxzzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
