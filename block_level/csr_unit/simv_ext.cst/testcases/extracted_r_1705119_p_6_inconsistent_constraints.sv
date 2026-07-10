class c_1705119_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705119_6;
    c_1705119_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zzz1zxxzzx11z1xz1zx01xx1z11x11xzzxxxzxzxxxxzxzxzxzzxxzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
