class c_1702710_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702710_6;
    c_1702710_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01011zx11xzzz01zz0zx0100xx0zxxzzxzxzzzxzxzzxzxxxxzxzxzxxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
