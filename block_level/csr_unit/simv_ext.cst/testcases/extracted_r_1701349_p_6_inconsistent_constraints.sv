class c_1701349_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701349_6;
    c_1701349_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00xzz0xz1xz11x11xz0x1zzz0x10x1xzxxxxzxzzzxxzxzxzzzzxzxxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
