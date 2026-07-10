class c_1704712_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704712_6;
    c_1704712_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0001z1001xz1011011xxz00zz101xzzxxzxzzzzxxxzzxzzzzzzxxzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
