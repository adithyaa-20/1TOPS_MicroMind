class c_1704453_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704453_6;
    c_1704453_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx1z10x0101z11x0z10xzx0zxxzx11xzxxxxzzzxxxxxxxzzzxzzxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
