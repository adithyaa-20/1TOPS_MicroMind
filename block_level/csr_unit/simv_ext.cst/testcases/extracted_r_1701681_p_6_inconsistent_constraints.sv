class c_1701681_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701681_6;
    c_1701681_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z000zxz1x00x1xx011x1z0000xxxx1xzxxxxxxzzzxxxxzxzzzzzzzzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
