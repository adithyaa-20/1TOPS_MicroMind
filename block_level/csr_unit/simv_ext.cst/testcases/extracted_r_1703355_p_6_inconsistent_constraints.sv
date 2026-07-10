class c_1703355_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703355_6;
    c_1703355_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000z010xx1zxz1x1z11z1xz1zz1xzxxxxxzzxzzxxzxzzzzxxzzzxzzzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
