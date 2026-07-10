class c_1703944_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703944_6;
    c_1703944_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zx110x0xx1z1z0101x0z010zx0xzzxzxzzxzxzxzxxxzzxxxxzzxzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
