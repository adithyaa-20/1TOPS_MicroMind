class c_1704992_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704992_6;
    c_1704992_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz0111zz00zzx10110z0zxxz11x1xxxzxzxzzzzxxzzxzxxzxzxzxxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
