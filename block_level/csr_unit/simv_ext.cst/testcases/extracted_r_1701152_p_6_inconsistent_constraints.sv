class c_1701152_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701152_6;
    c_1701152_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10x10zx1x00x11xzxz00z10xxzzz1zzzxzxxxxxzzxzzzxxzzxzxzxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
