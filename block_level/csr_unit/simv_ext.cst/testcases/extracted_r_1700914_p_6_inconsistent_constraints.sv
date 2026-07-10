class c_1700914_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700914_6;
    c_1700914_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0000zxxx10x0xxxz01zx11x0z1xx1x1zxxxzxzxxzzzxxxxzxxxxzxxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
