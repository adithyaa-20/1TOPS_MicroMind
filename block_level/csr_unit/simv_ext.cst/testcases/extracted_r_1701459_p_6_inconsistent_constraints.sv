class c_1701459_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701459_6;
    c_1701459_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1x1111x10xz11xx01zzx000xzxzz0xzzzxxxzzxxxzzzzxxxzxzzxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
