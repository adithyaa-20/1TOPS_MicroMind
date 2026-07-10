class c_1704060_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704060_6;
    c_1704060_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1z11x0z1x0zx0zx010x11x1z0x0zzzxxzxxxzxxzxzzxxxxxxzxzxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
