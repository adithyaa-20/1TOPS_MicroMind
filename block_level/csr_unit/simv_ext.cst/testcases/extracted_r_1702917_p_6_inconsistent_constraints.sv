class c_1702917_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702917_6;
    c_1702917_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z01zx00z00010x1zzz0z100zzxz0xzzxzzzzxzzxzxxzxzzxzzzzzxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
