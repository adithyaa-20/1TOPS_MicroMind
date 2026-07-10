class c_1703501_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703501_6;
    c_1703501_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0001zxxx1z1xzxx101z1010x0z0zzzzzzxzzzzxxzzzzxzzxxzxxxxzxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
