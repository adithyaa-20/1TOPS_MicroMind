class c_1703147_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703147_6;
    c_1703147_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z011z1xx01zxz1xxxxx01000xxzz1010zxxxxzzxxzzxzzxzxzzxzzzzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
