class c_1700535_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700535_6;
    c_1700535_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz011xzzz1100z1zz01zz1xzzzzz10z0zxzzxxzxzzxzxzxxzzzzzxxxzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
