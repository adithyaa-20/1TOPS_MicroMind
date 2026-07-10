class c_1701682_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701682_6;
    c_1701682_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10xx0zx11x1xxz00x0x0xz00z0xz1x1zzxzxzzzxxzzxxzxzzzzzxxxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
