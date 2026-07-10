class c_1702218_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702218_6;
    c_1702218_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0x11110x1xz01x10zz01x0zxx1z11zzzzxxxxzxzxzzxzzzxzxzzzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
