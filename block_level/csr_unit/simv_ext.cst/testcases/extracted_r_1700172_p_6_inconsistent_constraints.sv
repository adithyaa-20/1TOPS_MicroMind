class c_1700172_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700172_6;
    c_1700172_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz00zz0zzz0x11z1xx0111zz10111xxxxxxzzzzxzzzxxzxxxxxxxzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
