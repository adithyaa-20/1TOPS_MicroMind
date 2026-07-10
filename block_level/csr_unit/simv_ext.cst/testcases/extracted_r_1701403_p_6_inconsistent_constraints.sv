class c_1701403_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701403_6;
    c_1701403_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01x1x00x11x1x1x1zx0zz0010zz0011zxxzzzzzxzzzxxxxxzzzxxxxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
