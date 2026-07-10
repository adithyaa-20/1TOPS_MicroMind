class c_1705162_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705162_6;
    c_1705162_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1010x10zx0xz0zx0xx111x1100zx1z0xxxzxxzxzzzzxxzzzzzxxxzzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
