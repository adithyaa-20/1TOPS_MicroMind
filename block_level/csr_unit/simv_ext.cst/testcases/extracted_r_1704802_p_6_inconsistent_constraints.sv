class c_1704802_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704802_6;
    c_1704802_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx10zxz1z00z11z1x11x1xxx1zzz11xzxxzzxxzxzzxzxzzzzxxzxzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
