class c_1703332_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703332_6;
    c_1703332_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z001110z010100x01x1x1z10xxzzx0zzxzxzzxzzzxzzzxzzxxzxzxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
