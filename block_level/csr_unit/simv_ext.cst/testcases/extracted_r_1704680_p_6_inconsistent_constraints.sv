class c_1704680_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704680_6;
    c_1704680_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0zz010z10xz1x0z00x0zx100zzzx0zzxzxzxxxxzxzzxzxxzxzxxzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
