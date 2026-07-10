class c_1704683_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704683_6;
    c_1704683_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx1z11xzxzz0xx0x110z0x0111z1xx0xxxzxxzzxxzzxzxzzzxxxxxzzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
