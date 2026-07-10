class c_1701608_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701608_6;
    c_1701608_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x001xx0zx10z000z1z1011111zz0xzzxzzxzzxxxzzxzzxxxzxzzxxzxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
