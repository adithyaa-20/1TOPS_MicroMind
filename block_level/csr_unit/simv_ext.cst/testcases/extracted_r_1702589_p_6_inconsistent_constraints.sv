class c_1702589_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702589_6;
    c_1702589_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0zzz1x1xxzx1zxzxx0zxxx0x1zxx0xzxxzxxxzzxzxzxxxxxzxxzxxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
