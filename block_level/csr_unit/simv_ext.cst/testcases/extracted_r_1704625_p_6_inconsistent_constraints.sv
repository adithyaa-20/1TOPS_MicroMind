class c_1704625_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704625_6;
    c_1704625_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1001x00z11xxz0xz11z1zz00xz10x1z0xxxzxzxxzxzxxxzxzxzxxzzzxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
