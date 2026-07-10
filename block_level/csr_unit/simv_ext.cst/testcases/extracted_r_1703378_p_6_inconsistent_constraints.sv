class c_1703378_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703378_6;
    c_1703378_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz110x11z1x0z1xx0xz11x0xxxz01zxzzxzzzzzzzxzzxzxzzzzxzxxxzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
