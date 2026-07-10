class c_1702253_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702253_6;
    c_1702253_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zzzxxz1zz11xx0x0z00z1z010x111xzzzzzzzzxzxzzzxzzzzzxxxzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
