class c_1702761_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702761_6;
    c_1702761_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xz1z11x111zxx10zx00zx1xz0x110xzxzxzxzzzxzzzxzxzzzzxzzzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
