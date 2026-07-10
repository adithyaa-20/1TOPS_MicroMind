class c_1702950_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702950_6;
    c_1702950_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0101xz0z011xz010zzxx10xx00z10xxzxxxxzxxxzzxxzxzzxxzzzxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
