class c_1703632_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703632_6;
    c_1703632_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx0100z1xzzx1z0xzxzzx1zz0z111zxzxxzxzzzxzxzxxxzxxzxxzxzxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
