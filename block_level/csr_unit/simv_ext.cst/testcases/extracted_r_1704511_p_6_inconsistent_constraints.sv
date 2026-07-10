class c_1704511_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704511_6;
    c_1704511_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010x01x000z001zx00xz011zx110100zxxxzxzzzzzxzxzzzzzzzzxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
