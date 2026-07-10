class c_1704431_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704431_6;
    c_1704431_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0zxzzx1xz10zz0011z11x11100xz0xzxxxxzxxxxxxzzzxzzzzxxzxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
