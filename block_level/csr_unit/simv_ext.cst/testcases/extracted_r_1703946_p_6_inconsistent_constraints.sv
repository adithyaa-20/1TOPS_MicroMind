class c_1703946_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703946_6;
    c_1703946_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx1x1100z1xx000z01x0z01100xx00zzzxzzzzxxxxxzxzxxzzxzzzxzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
