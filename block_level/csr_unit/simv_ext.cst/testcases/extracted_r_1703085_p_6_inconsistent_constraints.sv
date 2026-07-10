class c_1703085_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703085_6;
    c_1703085_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0xzz0xxxxxz1zz0x00xxzxz11xz01xzxxxzzxxxxzxxxzzzxxzzzxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
