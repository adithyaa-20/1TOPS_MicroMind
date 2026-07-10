class c_1700610_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700610_6;
    c_1700610_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1z0z01011xxx01zzzx01zx00zzx11zzzxxzzzxxxzzxzxxzzxzxzxxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
