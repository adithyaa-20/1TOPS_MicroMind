class c_1703187_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703187_6;
    c_1703187_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x10xx1111x1x00011x1zxxzx0z0x1xzxxzxxzzxzxxzxxxxzxzzxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
