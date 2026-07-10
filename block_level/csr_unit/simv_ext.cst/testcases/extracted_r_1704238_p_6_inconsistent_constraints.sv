class c_1704238_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704238_6;
    c_1704238_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z1011xzx0zxx100x1x001101xx001zxzxxzxzzxxxzxzzzzxxzxxxxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
