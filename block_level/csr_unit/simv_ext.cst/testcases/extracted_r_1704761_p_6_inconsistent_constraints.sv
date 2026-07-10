class c_1704761_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704761_6;
    c_1704761_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz0000z11zxzxzzzz1z0xz00z1z1zzxxxzxxzzxzzxxxzzxxxzxzzxxxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
