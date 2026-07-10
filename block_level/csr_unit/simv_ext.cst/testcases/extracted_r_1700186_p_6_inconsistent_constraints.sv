class c_1700186_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700186_6;
    c_1700186_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1xzzz01xx111z0xzxx10zzxxx1zx0zzxzzzzzzxxxzzxzxxzxxxzzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
