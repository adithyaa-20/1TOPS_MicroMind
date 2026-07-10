class c_1702194_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702194_6;
    c_1702194_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0001zxzzz0xx00x1z001zx0zxxzx1z1zxxxxxzzzxxzxzzxxxzxxxxzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
