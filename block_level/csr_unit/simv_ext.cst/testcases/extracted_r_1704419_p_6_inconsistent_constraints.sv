class c_1704419_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704419_6;
    c_1704419_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xxz0z1zzx0xx01x10xx1z111xzxzxzxxxzxzxzzxxzzzxzxzzzzzzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
