class c_1704693_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704693_6;
    c_1704693_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzxxxz10000xz0zxx0100x0100x00xzzxxxzzzzxxzzxxzzxzxzxzzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
