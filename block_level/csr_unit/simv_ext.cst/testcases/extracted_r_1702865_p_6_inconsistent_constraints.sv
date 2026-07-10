class c_1702865_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702865_6;
    c_1702865_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110zzzz0zx10xxzz0x0zzxz00110000zzxxzzzxxzzzzxzxxzxxzxxxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
