class c_1702416_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702416_6;
    c_1702416_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx000xzxz01x0x10xzxx1000zz111zzxzzzxxxxxxzxxzzzzzxxzzxxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
