class c_1701438_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701438_6;
    c_1701438_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z11x00x1zxx1z1x0x00zx00010x0zzxxzxzxxzzxxxzzzzzzxxzzxxzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
