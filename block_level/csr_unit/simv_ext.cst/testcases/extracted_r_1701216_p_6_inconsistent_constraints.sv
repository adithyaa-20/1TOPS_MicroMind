class c_1701216_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701216_6;
    c_1701216_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1001z01010x01zx101x1x110zxzz0z0xzxzxzxxxzzzzxzzzzxzzzzzxzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
