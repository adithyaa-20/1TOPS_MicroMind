class c_1701137_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701137_6;
    c_1701137_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0000z11zx0zzz10xx01z1z1xx1z0100xzzzxzzxxxxzzxzzxxxzzzzzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
