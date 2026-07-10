class c_1700996_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700996_6;
    c_1700996_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zzz00xz00zz0zzz1x00101xxx1xxxxzzxxzzxxxzxxzzzzxzxxzzxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
