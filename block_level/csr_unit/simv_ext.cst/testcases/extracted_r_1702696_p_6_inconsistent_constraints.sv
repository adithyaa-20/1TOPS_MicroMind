class c_1702696_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702696_6;
    c_1702696_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz0z1zzz0xx0x0z1011x00010001zzzxzxzxxzzzxzxzxzzxxxxxxzxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
