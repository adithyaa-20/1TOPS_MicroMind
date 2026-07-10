class c_1702297_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702297_6;
    c_1702297_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzx0z0111zxz0x1zzzzzxz1x011zx1zxzzxzxzzxzzzzzzxxzxxzxxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
