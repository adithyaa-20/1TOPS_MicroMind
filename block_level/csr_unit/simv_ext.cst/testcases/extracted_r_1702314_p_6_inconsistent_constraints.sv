class c_1702314_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702314_6;
    c_1702314_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz11xzzz1xzx010x1x0110x10zx0zxzzxzzzxxxzzxzxxzzxzzxxxxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
