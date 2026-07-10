class c_1704180_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704180_6;
    c_1704180_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11z111zx0xxz0xxz0zx0xzz01100z1xzzxxzzxxxxxzxzxzzzzxxzzzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
