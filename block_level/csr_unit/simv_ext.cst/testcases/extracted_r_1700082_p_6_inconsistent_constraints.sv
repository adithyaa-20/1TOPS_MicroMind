class c_1700082_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700082_6;
    c_1700082_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x0x0zx010zzz1001x1xz101010101xxxzxzzzzxzzzxxzxxxxxxxzxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
