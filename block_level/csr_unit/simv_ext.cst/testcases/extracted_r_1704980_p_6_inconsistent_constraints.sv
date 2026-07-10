class c_1704980_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704980_6;
    c_1704980_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzx111zxz101xzzx0xx01100x0xx11zxzxxzxxxzxxxxxzzxzxxzzzxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
