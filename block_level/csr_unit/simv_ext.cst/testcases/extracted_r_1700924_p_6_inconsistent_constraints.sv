class c_1700924_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700924_6;
    c_1700924_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzz0x1z1x1x0x01xx01xxxxzx11x01xxxxxxxxzxxzxxzzxzzxxxzxzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
