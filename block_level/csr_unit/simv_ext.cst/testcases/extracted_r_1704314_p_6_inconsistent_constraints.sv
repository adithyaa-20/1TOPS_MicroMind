class c_1704314_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704314_6;
    c_1704314_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x111x1zz0x1x100zx1001110x0zxxxxzxxzxzxzzzzxzzzzzzzzxxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
