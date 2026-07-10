class c_1701029_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701029_6;
    c_1701029_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x111xz1x1zx00x00x1zzz0xz1zzxx1zxzzzzxxxxzzzxzxxxxxxxzxzzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
