class c_1704049_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704049_6;
    c_1704049_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1100x0000100zx1zxz10zzx0101zxzzxxzzzzxzxxxzzxzxzxzzxxzxxzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
