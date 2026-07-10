class c_1701051_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701051_6;
    c_1701051_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzz10zzx1zzx0xxx0zxxzzz11111zxxzxxzzxxxxxxzxxzxxxxxxxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
