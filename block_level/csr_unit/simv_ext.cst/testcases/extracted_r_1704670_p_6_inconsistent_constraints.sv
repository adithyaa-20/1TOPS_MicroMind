class c_1704670_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704670_6;
    c_1704670_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxxz0xz11x000x000xz1x0xxxz0xx10xxzxzxxzzxzxxxxxxzxzzxzxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
