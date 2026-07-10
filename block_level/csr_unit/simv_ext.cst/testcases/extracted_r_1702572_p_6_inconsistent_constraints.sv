class c_1702572_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702572_6;
    c_1702572_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11110zxz10z1x01xzxz1zxx10zx0x0x0xxxxzxzxzxzzzxzxxzzxxzxzxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
