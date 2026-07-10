class c_1702485_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702485_6;
    c_1702485_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z101x1z0z1xz1z0x11z0xz111z1z000xzxxxxxzxzxzzzxxzzxzzzxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
