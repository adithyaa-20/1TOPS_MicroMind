class c_1704673_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704673_6;
    c_1704673_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x0zx00z11zzzzz10xx01xzxz11000zzxxzxxzzxzxzzzxzxzzzxzzxxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
