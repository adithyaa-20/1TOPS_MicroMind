class c_1703222_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703222_6;
    c_1703222_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx011110xzx1x0x01x1001zx1xx10zzzxxxxzzzzzxzzzxzxxzzxxzzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
