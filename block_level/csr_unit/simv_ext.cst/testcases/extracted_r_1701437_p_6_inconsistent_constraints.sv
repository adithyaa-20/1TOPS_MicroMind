class c_1701437_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701437_6;
    c_1701437_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1110zzz0011zz10x11x011x00x0xzxzxxzzzzzxzzzzxzzxxzxzzzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
