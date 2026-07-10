class c_1702062_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702062_6;
    c_1702062_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0x1111zz1zx11000011z0zxx10zx0xxxxzxxxzxzxzxxxzxxzzxzzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
