class c_1702938_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702938_6;
    c_1702938_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx1zx0x01xxxzxxxz0111xzzz0x0xzzxzzxxxxzzzzzzzxxxzzzzxzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
