class c_1703434_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703434_6;
    c_1703434_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx1zx01x100x1101z11x0xzx0x1zx0xxxzzzxxzzzxzxzxzzzxxxxzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
