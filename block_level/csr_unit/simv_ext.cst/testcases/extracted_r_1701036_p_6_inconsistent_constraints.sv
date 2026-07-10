class c_1701036_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701036_6;
    c_1701036_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzx1100x1z0x0011101z1x010z011zzzzxxzzzxxzzxxxzxxzxzzxxxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
