class c_1700716_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700716_6;
    c_1700716_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzx0z1x0x0xzx0xx01zzzxz0x1z0zz1xxzxzxzxxzzzzxxxxxxzzxxzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
