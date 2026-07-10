class c_1701972_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701972_6;
    c_1701972_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzz111xzx1xx1x111xxx11z1zz01xzzxxxzxzzxzxzxzxzxzxzxzzxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
