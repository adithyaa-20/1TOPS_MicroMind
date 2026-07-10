class c_1700298_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700298_6;
    c_1700298_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0zzzx0111xxxxzxx11z0xxx0xz11zzxxxzzxzzxxxxxzzxxzzzxxzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
