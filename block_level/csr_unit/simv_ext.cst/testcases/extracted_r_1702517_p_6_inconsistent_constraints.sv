class c_1702517_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702517_6;
    c_1702517_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110x011x0zzz10x111zz0z0zxzx0x0z0zzzxzzzxzxzxzzzxzzzzzzzzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
