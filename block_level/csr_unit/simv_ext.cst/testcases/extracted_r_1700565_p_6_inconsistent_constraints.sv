class c_1700565_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700565_6;
    c_1700565_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx100zx01x0z010z0z011zx1zz011xzxxxzxzzzzxzxzxxzxzzxzzzzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
