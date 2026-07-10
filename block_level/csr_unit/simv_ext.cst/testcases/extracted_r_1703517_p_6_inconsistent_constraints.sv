class c_1703517_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703517_6;
    c_1703517_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10z0xz1zx0zxz0x011xz100z111xzxzzzzzxxxzzzzxxxzzzzxxzxzxxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
