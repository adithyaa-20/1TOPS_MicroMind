class c_1705082_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705082_6;
    c_1705082_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11010001x110x1xxzz0zx01zxxz1z1x1zzxzxxxxxzzxzxxxzzzzzxzzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
