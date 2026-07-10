class c_1703298_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703298_6;
    c_1703298_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzxz1xx01010zz0xz01x1111z011zxzzxxxxzxxzxzxzzzxzxzxzzzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
