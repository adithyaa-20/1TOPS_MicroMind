class c_1700086_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700086_6;
    c_1700086_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1x01011110zx00xx1x111xx000z01xzxxxxzxxxzzzzzzxzxzzxzxzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
