class c_1700976_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700976_6;
    c_1700976_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x1xx000001zz0z101x00z0x000z1xzxzzzzzzzzzxzxxxzxxzzxxxzzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
