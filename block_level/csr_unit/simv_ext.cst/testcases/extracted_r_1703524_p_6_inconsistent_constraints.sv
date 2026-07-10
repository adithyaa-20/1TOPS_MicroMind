class c_1703524_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703524_6;
    c_1703524_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzz1z000x1xzz010xx100xxz1z11xx1zxxxzzxzxzzzzxxzzxzzzzxxzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
