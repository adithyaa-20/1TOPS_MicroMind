class c_1701346_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701346_6;
    c_1701346_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzx1xzz110x010zxxzzz10xxxz111xzxzxzxxxxxzzxzxxzzxxxxzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
