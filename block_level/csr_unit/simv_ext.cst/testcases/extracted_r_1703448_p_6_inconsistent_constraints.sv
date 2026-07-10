class c_1703448_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703448_6;
    c_1703448_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxxzzzzz1zzzxxxx10zxx0zx01001xxzxxzzzzxxxzzzxzzxxxzxzxxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
