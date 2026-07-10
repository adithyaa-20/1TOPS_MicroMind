class c_1703559_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703559_6;
    c_1703559_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zz10xzzx0zzzxxxz1x1xx1xx00100zxxzxxzxxxzzzxzzzxzxxzxzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
