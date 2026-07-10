class c_1702570_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702570_6;
    c_1702570_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0x00zxx1x0zzzzzzxx01xx1100z10zzxxzzxzxxxzzxxxzzxzxxxzxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
