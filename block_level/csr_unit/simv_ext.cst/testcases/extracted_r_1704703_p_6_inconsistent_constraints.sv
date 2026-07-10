class c_1704703_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704703_6;
    c_1704703_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1xx000z110x01zz10zx1x1x101x10zxzxxxzxzxzxzzzxzzxzzzzzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
