class c_1700707_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700707_6;
    c_1700707_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0x10001xzzx1xzz0110xxx110010zzxxzxxxzzzzzxzxxzxxzxxzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
