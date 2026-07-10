class c_1703169_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703169_6;
    c_1703169_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xzzxzz0x0z0x1x01x1011x0xz0x1xxxzzzzxxxzzxzxxxzzxzxzxzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
