class c_1700108_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700108_6;
    c_1700108_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1z011zxz00xz0z0z1z1011z000zx1xzzzzxzxxzxzxxzzxzzzzxxzzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
