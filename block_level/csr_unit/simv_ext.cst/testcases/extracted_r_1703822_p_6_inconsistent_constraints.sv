class c_1703822_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703822_6;
    c_1703822_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10xx0x011x0z10z0x11x100x100xxzxxzzxzxzzzxxxzxxzzzxzzzzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
