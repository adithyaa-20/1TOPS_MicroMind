class c_1704123_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704123_6;
    c_1704123_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z11z1zz0zzz11x0x00zxz1z01xxzxxzxzxxxxxzzzzxzzzxxxzzxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
