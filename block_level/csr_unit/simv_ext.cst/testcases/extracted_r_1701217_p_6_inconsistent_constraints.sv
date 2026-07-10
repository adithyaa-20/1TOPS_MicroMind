class c_1701217_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701217_6;
    c_1701217_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10zz0111x01x1z1zzxx0xz1zx011x1xzzxzxzxxxxzxzzxxzzxzzzzzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
