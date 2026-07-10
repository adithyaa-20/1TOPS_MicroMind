class c_1704911_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704911_6;
    c_1704911_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011xz00xx00xxxx1z0xz11z1z011z0zzxxxxxzxxzzzzzzzzzzxzxxzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
