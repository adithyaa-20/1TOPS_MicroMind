class c_1704672_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704672_6;
    c_1704672_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x1x0x0z1xx10xzzxz0zxx1001x110zxzxxxzxzxxzxxzxzxxzzzzzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
