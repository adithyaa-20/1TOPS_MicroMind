class c_1702105_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702105_6;
    c_1702105_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z00zzzxxz110zxxxx010xzxxx0zzzxzzzzzzzzzzzzxxzxxzxxzzxxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
