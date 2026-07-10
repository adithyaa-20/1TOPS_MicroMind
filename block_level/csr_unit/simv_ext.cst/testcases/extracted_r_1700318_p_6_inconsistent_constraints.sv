class c_1700318_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700318_6;
    c_1700318_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0z0zzxz1z01xxzz1x0x11x110zzz0zxzxxzxxzxzzzxzxzxzzzzzxxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
