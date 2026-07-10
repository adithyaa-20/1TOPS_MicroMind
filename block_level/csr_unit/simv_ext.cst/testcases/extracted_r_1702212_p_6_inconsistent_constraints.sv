class c_1702212_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702212_6;
    c_1702212_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00zzz1z1x00zz10z1zx0xx00x0xx0xzzxzzxzxxxxxzzxxxzxxzxxxxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
