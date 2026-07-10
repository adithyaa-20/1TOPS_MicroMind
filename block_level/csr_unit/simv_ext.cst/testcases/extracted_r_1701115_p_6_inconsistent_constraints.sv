class c_1701115_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701115_6;
    c_1701115_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z100xz110x11x1zxz0z1z00xz0x0zzzzxxxzzzxzzzxxxxzzxzzxzzzxzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
