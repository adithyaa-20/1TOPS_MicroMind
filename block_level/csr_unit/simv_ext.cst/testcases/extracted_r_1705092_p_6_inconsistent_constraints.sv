class c_1705092_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705092_6;
    c_1705092_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011x000x1zzz101xx1x1x1xzz1xx1z0xzzzzxzzzxzzxxzzzzzzxxzzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
