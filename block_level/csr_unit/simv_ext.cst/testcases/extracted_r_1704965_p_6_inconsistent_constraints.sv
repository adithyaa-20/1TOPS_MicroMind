class c_1704965_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704965_6;
    c_1704965_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010000xz1xx0z11zz1zzxz1xzx11x0x1xzzxzzxzxxzxxzzxzxzxzxxxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
