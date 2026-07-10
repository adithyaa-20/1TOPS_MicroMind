class c_1704218_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704218_6;
    c_1704218_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xx00z0x101z10zx1x001x1z0x1zzz1zzzxxzzxzzzxzxxzxzxxxzxxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
