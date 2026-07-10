class c_1704063_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704063_6;
    c_1704063_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x1xxx1z000xzx0z1zx10x1xzxz1z1xxxxxxzzzxzzxzzzxzzxxxxxzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
