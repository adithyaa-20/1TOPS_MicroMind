class c_1704488_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704488_6;
    c_1704488_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11x0x0xx0zzz010xx10zxz1xx01xxzzxzzzxzzxzxzxzzzxxxxzxxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
