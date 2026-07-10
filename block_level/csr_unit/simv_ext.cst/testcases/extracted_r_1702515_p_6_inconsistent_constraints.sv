class c_1702515_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702515_6;
    c_1702515_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0xzx0z000x0x11z1zzx0z1xx1x1zxzzxxzxxxzzzxzxzxxzxzxzzzzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
