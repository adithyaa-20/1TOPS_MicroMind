class c_1702482_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702482_6;
    c_1702482_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx000z11zz0z00z11z1z000z1xzz11zxxxzzxxxxzxzzzxxxxxzxzzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
