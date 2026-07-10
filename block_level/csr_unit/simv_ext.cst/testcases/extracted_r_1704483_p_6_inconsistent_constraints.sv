class c_1704483_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704483_6;
    c_1704483_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z0zz101xxz0xzxzz10zz100110xzz1xzxxzzxzxzzzxzzzzzxzzxxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
