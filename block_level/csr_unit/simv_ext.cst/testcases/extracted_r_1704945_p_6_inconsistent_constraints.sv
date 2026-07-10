class c_1704945_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704945_6;
    c_1704945_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x001zx000xzxx11x1zz1z10z1x100x0zzxzzxzxzzxxxxzzxzxzzxzzzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
