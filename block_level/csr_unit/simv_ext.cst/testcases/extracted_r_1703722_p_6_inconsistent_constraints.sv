class c_1703722_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703722_6;
    c_1703722_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxxz0z10z1zxz10zz11x010xx1zzz1zzzxzzzxxzxzxxzzzxzxxzzzzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
