class c_1702123_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702123_6;
    c_1702123_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0xx1xz1xz0x1z01x0zz1x1xz100xzzxzxxxzzxxzzzxzzzxzzzzxxzzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
