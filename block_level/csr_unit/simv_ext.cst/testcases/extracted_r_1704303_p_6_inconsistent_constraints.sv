class c_1704303_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704303_6;
    c_1704303_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10x11xx00xz0xz1x1z1z11z10z00x0xxxzxzxzzxzxzzzxxxxxzxxxxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
