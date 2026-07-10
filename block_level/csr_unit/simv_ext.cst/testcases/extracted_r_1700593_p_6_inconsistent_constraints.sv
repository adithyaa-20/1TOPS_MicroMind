class c_1700593_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700593_6;
    c_1700593_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz1x1x1xzx1zxz0xxxx11xx1011xz1xzxxzxzxxzzzxzzzxzxzzzzzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
