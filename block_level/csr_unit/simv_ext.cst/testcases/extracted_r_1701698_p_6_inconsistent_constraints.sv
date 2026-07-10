class c_1701698_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701698_6;
    c_1701698_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x010x10111zz0z00010z010z11000z1xzzxxxxzzzzzzxzzzxzxzxxzzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
