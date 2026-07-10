class c_1702198_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702198_6;
    c_1702198_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0x0x101x1zx0011z11z10xx11x1xxxxxzxxzzxzzzxxxxxzzxzzzxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
