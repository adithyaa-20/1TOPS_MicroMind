class c_1704315_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704315_6;
    c_1704315_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzz01xz1xx0z010011xzx0zxz0z1xz1zxzzxzxzxxzzxxzxzxzzxzxxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
