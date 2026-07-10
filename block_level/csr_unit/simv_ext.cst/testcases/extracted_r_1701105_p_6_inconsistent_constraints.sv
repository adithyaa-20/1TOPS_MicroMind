class c_1701105_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701105_6;
    c_1701105_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101x0z11x1111000z01zx0xxxzx01110zzzzzzxzzzzzzxzzzzxzxzzzxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
