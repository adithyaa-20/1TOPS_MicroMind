class c_1703422_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703422_6;
    c_1703422_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx00z0xzzxz0z1z01zx01101z0xxx0zzxxzxxzzzxxzzxxxxzxxxzxxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
