class c_1704337_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704337_6;
    c_1704337_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz1xz0zzx01x1010x1z01x0z11001zzxzzxzzzxzxxzzzzzzxzzzxxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
