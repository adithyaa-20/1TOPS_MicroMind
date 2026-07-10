class c_1704417_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704417_6;
    c_1704417_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10z0001z0z0z0z000z10z1x10xxz0xxzzzxxzxxxxxzzxxxxzxxxzxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
