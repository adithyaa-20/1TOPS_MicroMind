class c_1701737_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701737_6;
    c_1701737_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0x11x1z1zx0x0z0zzz000110000xzxzxzzzxxxzzzzxzzxxxxzxxxzzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
