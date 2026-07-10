class c_1702349_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702349_6;
    c_1702349_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1z10zxx0zxzzz0x101zxzz1x1000x0zzxxxzzzxxzzxzxzxzzzxxzzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
