class c_1704058_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704058_6;
    c_1704058_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xzxx00xxzxxxx101zzx01xxz0111zxzzxzxxzzzxzzzxxzxzxzzzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
