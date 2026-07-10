class c_1702990_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702990_6;
    c_1702990_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0xxx1z00z0x1010x0001z1z11x00xzzxxzzxzzxzxzxzxzxzxzzzxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
