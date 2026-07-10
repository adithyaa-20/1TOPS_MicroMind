class c_1703999_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703999_6;
    c_1703999_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x00011x01x00x0x01010010x1x1x011zxxzxxzxxzzxzxzxzxxxzzzxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
