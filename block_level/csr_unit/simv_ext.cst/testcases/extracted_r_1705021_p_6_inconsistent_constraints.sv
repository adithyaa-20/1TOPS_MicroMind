class c_1705021_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705021_6;
    c_1705021_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zzzx0xx011xz0x10zz1z0xzzzx1z1xxxzxzzxxxzxxzzxzzzzzxzxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
