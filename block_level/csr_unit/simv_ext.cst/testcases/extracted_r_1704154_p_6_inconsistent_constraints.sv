class c_1704154_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704154_6;
    c_1704154_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0z00100xz10z10011x1zzzz1zxx01xxzxzzzxxzxxzzxzzxzxxzzxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
