class c_1703800_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703800_6;
    c_1703800_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxxx00z000x1x01xz0zx101010zzx1zzxxxzxxxxxxxzzzxzzzxzzxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
