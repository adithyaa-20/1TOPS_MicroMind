class c_1701579_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701579_6;
    c_1701579_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx0zx0x1110x0zz0x00zzz1x1xxx10zzzzzzxzzzxxzzzzzzxzzzxxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
