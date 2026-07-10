class c_1700715_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700715_6;
    c_1700715_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1101011zz11xzxx001z0xz0z1xzz0xxzzxzzzzxxzxxzzxzxzxzzzzzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
