class c_1704404_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704404_6;
    c_1704404_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x0xx1z0z1xxxzzx001x1101x10001xxzxxzzxzxxxzzzxxzzxxxxxzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
