class c_1703660_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703660_6;
    c_1703660_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z0z1xx10z11111110z0zxxxz10100zzzzzxxxzxxzxzzzxzxzzxxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
