class c_1704068_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704068_6;
    c_1704068_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zz1z1xx11111z1z1x1zxx1x1010x1zzzxxxxzzzzxzzzzzzzzxzxzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
