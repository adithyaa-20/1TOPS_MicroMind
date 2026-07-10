class c_1704550_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704550_6;
    c_1704550_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1xzz10x00xx0x0xx1x1xx10x0x1xzzzxxzxxxzzzzxzxxzzxxzzxzxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
