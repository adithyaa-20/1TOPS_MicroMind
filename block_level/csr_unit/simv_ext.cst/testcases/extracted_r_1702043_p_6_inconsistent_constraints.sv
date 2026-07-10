class c_1702043_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702043_6;
    c_1702043_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000z0zzz0x1zzzx0101011011000z0zzxxzzxxxxxxzxxzxzzxxxzxxzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
