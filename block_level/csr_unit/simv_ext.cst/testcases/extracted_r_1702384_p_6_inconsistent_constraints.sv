class c_1702384_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702384_6;
    c_1702384_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011101x0xzx011zxx11z1010zzx1z0zzxxxxxxzxxzzzxxzxzzzzxzzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
