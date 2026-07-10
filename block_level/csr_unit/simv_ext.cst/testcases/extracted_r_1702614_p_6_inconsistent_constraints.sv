class c_1702614_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702614_6;
    c_1702614_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x00xz01zx110xx1x000x1001zxz0zzzxzzzzxxzxxzxzxxzzxzzzzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
