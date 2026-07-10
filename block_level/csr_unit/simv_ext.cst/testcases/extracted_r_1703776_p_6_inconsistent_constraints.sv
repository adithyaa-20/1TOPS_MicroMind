class c_1703776_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703776_6;
    c_1703776_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1zx110010x11z0z0xxx1zzz000xz1zxzzxxxzzzzxzxxxzxxxxxzxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
