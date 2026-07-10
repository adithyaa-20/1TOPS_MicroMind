class c_1703994_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703994_6;
    c_1703994_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01100x0xzz1000101010x0zz1z0zzxxxzzzzzzxxzxxxxxxxzxxzxzxzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
