class c_1701097_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701097_6;
    c_1701097_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0x1zz01001011z1xzz0zzx0x1xx01xzzzxzzzxxzxzxxzxxzzxzzxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
