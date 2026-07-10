class c_1701712_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701712_6;
    c_1701712_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z01100zzzx00x1x0x10z01xxz0x1zxzxzxzxxxzxzxxzxxxxzzzxzxxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
