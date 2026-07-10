class c_1704157_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704157_6;
    c_1704157_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101x010x100zz000zz1z0zx1x1000011xxxzxxzxzzxxzzzxxxxzxxzzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
