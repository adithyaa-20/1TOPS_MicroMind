class c_1704004_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704004_6;
    c_1704004_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101xx101zzz1z010z10xx0x00z10x1xxzxzxxzxxzxxxxxxzzzxxxzxxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
