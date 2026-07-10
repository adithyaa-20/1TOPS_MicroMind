class c_1700340_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700340_6;
    c_1700340_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x1z1x0x0zx0x1x00x101x11xzxx1zzxxxxzzxxzxzxzxxxxxzzzzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
