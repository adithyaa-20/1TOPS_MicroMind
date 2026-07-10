class c_1700305_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700305_6;
    c_1700305_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01000zx10000x00z0001xzzz0z0xzxxzxzxxzxxxxxzxxxxxxzxzzxxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
