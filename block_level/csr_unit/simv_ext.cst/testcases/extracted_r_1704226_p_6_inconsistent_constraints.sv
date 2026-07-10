class c_1704226_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704226_6;
    c_1704226_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z11x0xzx010x1z1x10z0z1x110110zxxzzzzxzxzxxxxxxzxxxzzxxzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
