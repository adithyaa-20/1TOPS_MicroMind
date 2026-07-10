class c_1703576_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703576_6;
    c_1703576_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0z0xz0xzxx0zzz1z1x0x1110z0zx0zxxzzxxzxzzzzzzxzxzxzxxxzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
