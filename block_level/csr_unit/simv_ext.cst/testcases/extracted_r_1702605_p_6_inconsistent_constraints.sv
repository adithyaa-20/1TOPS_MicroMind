class c_1702605_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702605_6;
    c_1702605_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xzz0x11z00z0x01xzx1x10xxx000xzzxzzzzzxxxzzxxzxxxxzzzzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
