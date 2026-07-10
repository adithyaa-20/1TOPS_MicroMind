class c_1702309_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702309_6;
    c_1702309_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1x111zzzx0x1xzzx0xz1xz1zx0x11zzxzzxxxzxzzzzzxzxzxzzxzzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
