class c_1704887_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704887_6;
    c_1704887_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10111zxxx1xzx0100100111000xx1x0zzzzzzzzxxzxxzzzzxxzzxxzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
