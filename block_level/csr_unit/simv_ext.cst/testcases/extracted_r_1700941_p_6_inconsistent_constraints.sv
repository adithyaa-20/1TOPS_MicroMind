class c_1700941_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700941_6;
    c_1700941_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxzz0x1x1101z1zzz0110zx10zzxx11zxzxxzzzzzxzzxxzzzzxzxzzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
