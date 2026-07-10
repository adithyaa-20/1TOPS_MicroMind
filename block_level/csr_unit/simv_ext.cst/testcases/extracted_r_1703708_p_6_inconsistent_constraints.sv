class c_1703708_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703708_6;
    c_1703708_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz01x10100z1x0z0zzz0z00z1xxz11zxzzzxzzxxzxxzxxzxxxzxxxzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
