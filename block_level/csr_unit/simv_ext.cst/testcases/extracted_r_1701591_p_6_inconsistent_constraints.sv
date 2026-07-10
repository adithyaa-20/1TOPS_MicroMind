class c_1701591_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701591_6;
    c_1701591_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz01xx0zzxzzxzx0000x01xx1zzz10xzxxxxxzzxzzxzxxzxzxzxxxzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
