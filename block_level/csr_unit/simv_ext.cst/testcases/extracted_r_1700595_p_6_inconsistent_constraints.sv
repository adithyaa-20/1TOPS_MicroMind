class c_1700595_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700595_6;
    c_1700595_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx1110101101zxz111xz1xzx10z0xxxxxxzxzzxzxxxzzzzxxzxzxzxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
