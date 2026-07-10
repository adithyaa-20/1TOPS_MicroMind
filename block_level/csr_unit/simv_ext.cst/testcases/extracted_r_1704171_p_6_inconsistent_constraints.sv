class c_1704171_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704171_6;
    c_1704171_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz01x0x01000x0010xz0x1x11z0xz01xxzxxxzxzxzzzxxxzxxxxxzxxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
