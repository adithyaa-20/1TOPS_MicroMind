class c_1702974_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702974_6;
    c_1702974_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111zxz0z1x1x10xxxz111xxzxxxz0z1zxzxxxxzxzzxzzzzzxxxxxzxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
