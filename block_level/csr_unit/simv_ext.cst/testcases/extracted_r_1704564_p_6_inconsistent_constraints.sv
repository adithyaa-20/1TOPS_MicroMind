class c_1704564_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704564_6;
    c_1704564_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0xx01000xxxz1zxxxx0x0xxzzz1zzzxzzzxzxzxxzzxxxxxxxxxxxzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
