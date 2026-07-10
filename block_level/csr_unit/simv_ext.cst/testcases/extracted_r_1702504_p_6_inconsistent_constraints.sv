class c_1702504_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702504_6;
    c_1702504_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xz00z11110xx100x1zx1x01xx000zzxzxxzzzzzxzxzxzxzzzzzzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
