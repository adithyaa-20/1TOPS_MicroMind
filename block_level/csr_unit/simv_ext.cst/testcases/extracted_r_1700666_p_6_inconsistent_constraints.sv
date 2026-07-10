class c_1700666_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700666_6;
    c_1700666_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1001x1xx10xz11z0z010zx01x1x1z1x1zzxxxxxzzzxxxzzxzxzzxxxxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
