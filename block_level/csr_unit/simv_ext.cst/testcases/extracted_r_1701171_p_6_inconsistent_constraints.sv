class c_1701171_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701171_6;
    c_1701171_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xzz0x0xz1zzzxzx0xxzz1zz1xx100zxzzxxxzxzzzzxzzxzzxxzxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
